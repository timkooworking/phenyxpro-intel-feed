-- Add the publisher's Audio category RSS using the existing metadata-only mode.
-- Requires the V3.0.6 RSS redirect hotfix or a later Worker.
INSERT OR IGNORE INTO source_registry (
  id, source_name, source_type, website_url, feed_url, market_regions_json,
  language, access_method, permission_status, permission_reference, status,
  priority, notes, max_items_per_run, feed_content_mode, created_at, updated_at
) VALUES (
  'src-newsshooter-audio', 'Newsshooter Audio', 'media',
  'https://www.newsshooter.com/category/audio/',
  'https://www.newsshooter.com/category/audio/feed/', '["Global"]',
  'en', 'public_rss_metadata', 'approved_public_editorial_metadata',
  'Publisher Audio page advertises this RSS. Direct browsing returned 20 dated, same-origin entries. https://www.newsshooter.com/robots.txt permits general access and limits training crawlers. https://www.newsshooter.com/llms.txt requests attribution and a link. Internal headline, date and linked publisher reference only.',
  'active', 85,
  'Audio category RSS only. May cover Hollyland, Maono and Sennheiser; no Xvive or FIFINE in the verified sample. The source name and original article link provide attribution.',
  20, 'editorial_metadata', datetime('now'), datetime('now')
);
