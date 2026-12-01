import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { DatabaseSync } from "node:sqlite";
import worker from "../src/index.js";

const db = new DatabaseSync(":memory:");
const folder = new URL("../migrations/", import.meta.url);
const apply = file => db.exec(readFileSync(new URL(file, folder), "utf8"));
for (const file of readdirSync(folder).sort()) {
  if (/^\d{4}_.+\.sql$/.test(file) && file.slice(0, 4) < "0015" && !file.startsWith("0003")) apply(file);
}
const migration = "0015_creator_audio_product_supplement.sql";
const snapshot = table => db.prepare(`SELECT * FROM ${table} ORDER BY id`).all();
const original = snapshot("articles");
const sources = snapshot("source_registry");
const watchlist = snapshot("brand_watchlist");
const events = snapshot("competitor_events");
apply(migration);
const added = snapshot("articles").filter(row => row.id.startsWith("creator-product-"));
assert.deepEqual(added.map(row => row.model).sort(), ["ECM-AX10", "Insta360 Mic"].sort());
assert.deepEqual(snapshot("articles").filter(row => !row.id.startsWith("creator-product-")), original);
assert.deepEqual(snapshot("source_registry"), sources);
assert.deepEqual(snapshot("brand_watchlist"), watchlist);
assert.deepEqual(snapshot("competitor_events"), events);
assert.ok(added.every(row => row.content_type === "New Product" && row.podcast_metadata === 0));
assert.ok(added.every(row => !new URL(row.canonical_url).hostname.endsWith("prnewswire.com")));
apply(migration);
assert.equal(snapshot("articles").length, original.length + 2);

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
const listed = briefing.items.filter(item => item.evidence.includes("scope:creator audio product supplement"));
assert.deepEqual(listed.map(item => item.brand).sort(), ["Insta360", "Sony"]);

db.exec("BEGIN");
db.exec("DELETE FROM articles WHERE id LIKE 'creator-product-%'");
const fixture = db.prepare(`INSERT INTO articles(
  id,canonical_url,title,collected_at,relevance_score,podcast_metadata
) VALUES (?,?,?,'2026-12-01T00:00:00Z',?,?)`);
fixture.run("existing-insta360", "https://www.newsshooter.com/2026/10/22/insta360-mic-e-ink-2-4ghz-wireless-microphone-system-with-32-bit-float-internal-recording/",
  "Existing Insta360 report", 60, 0);
fixture.run("low-score-sony", "https://www.mixonline.com/technology/news-products/sony-launches-spatial-audio-mic-for-smartphones",
  "Low-score Sony report", 20, 0);
apply(migration);
const supplements = snapshot("articles").filter(row => row.id.startsWith("creator-product-"));
assert.deepEqual(supplements.map(row => row.brand), ["Sony"]);
assert.equal(db.prepare("SELECT title FROM articles WHERE id='existing-insta360'").get().title, "Existing Insta360 report");
db.exec("ROLLBACK");
db.close();
console.log("Creator microphone additions, brand source links and existing Market News deduplication passed.");
