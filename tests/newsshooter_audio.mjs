import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { DatabaseSync } from "node:sqlite";
import worker, { __test } from "../src/index.js";

const db = new DatabaseSync(":memory:");
const folder = new URL("../migrations/", import.meta.url);
const migrations = readdirSync(folder).filter(file => file.endsWith(".sql")).sort();
const apply = file => db.exec(readFileSync(new URL(file, folder), "utf8"));
const existing = migrations.filter(file => file.slice(0, 4) < "0011" && !file.startsWith("0003"));
for (const file of existing) apply(file);
const registry = () => db.prepare("SELECT * FROM source_registry ORDER BY id").all();
const originalSources = registry();
const originalBrands = db.prepare("SELECT COUNT(*) AS count FROM brand_watchlist").get().count;
const migration = "0011_newsshooter_audio.sql";
apply(migration);
const source = registry().find(row => row.id === "src-newsshooter-audio");
assert.deepEqual(registry().filter(row => row.id !== source.id), originalSources);
assert.equal(originalSources.filter(row => row.status === "active").length, 9);
assert.equal(db.prepare("SELECT COUNT(*) AS count FROM brand_watchlist").get().count, originalBrands);
assert.equal(source.feed_url, "https://www.newsshooter.com/category/audio/feed/");
assert.equal(source.feed_content_mode, "editorial_metadata");
assert.equal(source.permission_status, "approved_public_editorial_metadata");
assert.equal(source.max_items_per_run, 20);
apply(migration);
assert.deepEqual(registry().find(row => row.id === source.id), source);
db.prepare("UPDATE source_registry SET status='needs_verification' WHERE id=?").run(source.id);
apply(migration);
assert.equal(registry().find(row => row.id === source.id).status, "needs_verification");
db.prepare("UPDATE source_registry SET status='active' WHERE id=?").run(source.id);

function statement(sql, args = []) {
  return {
    bind: (...params) => statement(sql, params),
    first: async () => db.prepare(sql).get(...args) ?? null,
    all: async () => ({ results: db.prepare(sql).all(...args) }),
    run: async () => ({ meta: db.prepare(sql).run(...args) })
  };
}
const env = {
  DB: { prepare: statement, batch: operations => Promise.all(operations.map(operation => operation.run())) },
  FEED_TOKEN: "fixture"
};
const authorization = { Authorization: "Bearer fixture", "Content-Type": "application/json" };
async function request(path, body) {
  const response = await worker.fetch(new Request("https://test.invalid" + path, {
    method: body ? "POST" : "GET",
    headers: authorization,
    body: body ? JSON.stringify(body) : undefined
  }), env);
  return { status: response.status, body: await response.json() };
}
const api = "/api/admin/v3/";
const monitor = await request(api + "source-monitor");
assert.equal(monitor.status, 200);
assert.equal(monitor.body.sources.filter(row => row.collectorEligible).length, 10);
assert.equal(monitor.body.sources.find(row => row.id === source.id).collectionStatus, "awaiting_first_run");

const xml = `<?xml version="1.0"?><rss version="2.0"><channel>
  <item><title>Maono PD500W wireless microphone</title>
    <link>https://www.newsshooter.com/2026/11/09/maono-pd500w/</link>
    <pubDate>Tue, 10 Nov 2026 00:45:27 +0000</pubDate>
    <description>Publisher text excluded from storage.</description><category>Audio</category></item>
  <item><title>External link</title><link>https://elsewhere.invalid/story</link>
    <pubDate>Tue, 10 Nov 2026 01:00:00 +0000</pubDate></item>
</channel></rss>`;
const realFetch = globalThis.fetch;
const outbound = [];
let feedStatus = 200;
globalThis.fetch = async (url, options) => {
  outbound.push(url);
  assert.equal(url, source.feed_url);
  assert.equal(options.redirect, "manual");
  const headers = { "Content-Type": "text/plain" };
  if (feedStatus === 302) headers.Location = "https://elsewhere.invalid/feed";
  return new Response(xml, { headers, status: feedStatus });
};
const collectSource = {
  id: source.id, name: source.source_name, url: source.feed_url, sourceType: source.source_type,
  maxItems: source.max_items_per_run, feedContentMode: source.feed_content_mode
};
try {
  const preflight = await request(api + "sources/check-feed", { id: source.id });
  assert.equal(preflight.status, 200);
  assert.equal(preflight.body.parsedItems, 1);
  assert.equal(db.prepare("SELECT COUNT(*) AS count FROM articles").get().count, 0);
  assert.equal((await __test.collect(collectSource, env, [])).added, 1);
  assert.equal((await __test.collect(collectSource, env, [])).added, 0);
  const article = db.prepare("SELECT source_name, canonical_url, summary, podcast_metadata FROM articles").get();
  assert.equal(article.source_name, "Newsshooter Audio");
  assert.match(article.canonical_url, /^https:\/\/www\.newsshooter\.com\//);
  assert.equal(article.summary, "");
  assert.equal(article.podcast_metadata, 0);
  for (const status of [302, 403]) {
    feedStatus = status;
    const preflight = await request(api + "sources/check-feed", { id: source.id });
    assert.equal(preflight.status, 502);
    assert.equal(preflight.body.httpStatus, status);
    assert.equal(preflight.body.parsedItems, 0);
  }
  assert.equal(outbound.length, 5);
  assert.ok(outbound.every(url => url === source.feed_url));
} finally {
  globalThis.fetch = realFetch;
  db.close();
}
console.log("Newsshooter Audio registry, preflight, attribution, deduplication and metadata-only collection passed.");
