import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { DatabaseSync } from "node:sqlite";
import worker from "../src/index.js";

const db = new DatabaseSync(":memory:");
const folder = new URL("../migrations/", import.meta.url);
const apply = file => db.exec(readFileSync(new URL(file, folder), "utf8"));
for (const file of readdirSync(folder).sort()) {
  if (/^\d{4}_.+\.sql$/.test(file) && file.slice(0, 4) < "0014" && !file.startsWith("0003")) apply(file);
}
const migration = "0014_target_brand_product_updates.sql";
const snapshot = table => db.prepare(`SELECT * FROM ${table} ORDER BY id`).all();
const history = ["articles", "brand_watchlist", "source_registry", "competitor_events"];
const before = history.map(snapshot);
apply(migration);
const first = snapshot("articles");
const products = first.filter(row => row.id.startsWith("target-product-"));
assert.deepEqual(first.filter(row => !row.id.startsWith("target-product-")), before[0]);
assert.deepEqual(history.slice(1).map(snapshot), before.slice(1));
assert.equal(products.length, 4);
const expected = {
  Maono: ["PD500W", "Availability Update", "retail_available_reported"],
  FIFINE: ["AMX3 / TK1 / M12 / SC9", "Product Preview", "trade_show_preview"],
  Hollyland: ["LARK M3", "New Product", "announced"],
  Sennheiser: ["Spectera SKM", "Availability Update", "shipping"]
};
for (const row of products) {
  const [model, type, status] = expected[row.brand];
  assert.equal(row.model, model);
  assert.equal(row.content_type, type);
  assert.ok(JSON.parse(row.evidence).includes("status:" + status));
  assert.equal(row.podcast_metadata, 0);
  assert.ok(row.relevance_score >= 35);
}
apply(migration);
assert.deepEqual(snapshot("articles"), first);

function statement(sql, args = []) {
  return {
    bind: (...values) => statement(sql, values),
    first: async () => db.prepare(sql).get(...args) ?? null,
    all: async () => ({ results: db.prepare(sql).all(...args) })
  };
}
const env = { FEED_TOKEN: "fixture", DB: { prepare: statement } };
const response = await worker.fetch(new Request("https://fixture.invalid/api/briefing.json", {
  headers: { Authorization: "Bearer fixture" }
}), env);
assert.equal(response.status, 200);
const briefing = await response.json();
const listed = briefing.items.filter(item => item.evidence.includes("scope:priority brand product updates"));
assert.deepEqual(listed.map(item => item.brand).sort(), Object.keys(expected).sort());
assert.ok(listed.every(item => item.contentKind === "article" && item.date && item.model));

db.exec("BEGIN");
const maono = products.find(row => row.brand === "Maono");
db.prepare("DELETE FROM articles WHERE id=?").run(maono.id);
db.prepare(`INSERT INTO articles (id, canonical_url, title, collected_at, relevance_score)
  VALUES ('already-collected', ?, 'Keep the Newsshooter title', '2026-12-01T00:00:00Z', 55)`).run(maono.canonical_url);
apply(migration);
const kept = db.prepare("SELECT id,title FROM articles WHERE canonical_url=?").get(maono.canonical_url);
assert.equal(kept.id, "already-collected");
assert.equal(kept.title, "Keep the Newsshooter title");
assert.equal(snapshot("articles").length, first.length);
db.exec("ROLLBACK");
db.close();
console.log("Verified target product statuses, default Market News inclusion and canonical URL deduplication.");
