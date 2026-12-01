-- Publicity leads cross-checked with independently reachable brand announcements.
-- Keep the brand's source URL. Avoid re-listing a known report already in Market News.
WITH products(id, canonical_url, title, source_name, published_at, brand, model, summary,
              status_tag, editorial_url, alternate_url) AS (
  VALUES
    (
      'creator-product-insta360-mic-202610',
      'https://www.insta360.com/blog/insta360-announces-new-mic.html',
      'Insta360 Mic: wireless microphone with E-Ink display and onboard recording',
      'Insta360 Official', '2026-10-22', 'Insta360', 'Insta360 Mic',
      'Insta360 made the Mic available globally on October 22. It offers an E-Ink display and supports 32-bit float recording on the transmitter when a microSD card is inserted.',
      'launched', 'https://www.newsshooter.com/2026/10/22/insta360-mic-e-ink-2-4ghz-wireless-microphone-system-with-32-bit-float-internal-recording/', NULL
    ),
    (
      'creator-product-sony-ecm-ax10-202610',
      'https://www.sony.de/presscentre/sony-stellt-das-ecm-ax10-vor-das-weltweit-erste-von-eclipsa-audio-zertifizierte-mikrofon-fur-smartphones',
      'Sony ECM-AX10: USB-C spatial audio microphone for smartphones',
      'Sony Press Centre', '2026-10-09', 'Sony', 'ECM-AX10',
      'Sony announced the ECM-AX10, a spatial audio microphone for compatible USB-C smartphones. It carries Eclipsa Audio certification. This date is from the German press release.',
      'announced', 'https://www.newsshooter.com/2026/10/08/sony-ecm-ax10-spatial-audio-microphone-for-smartphones/',
      'https://www.mixonline.com/technology/news-products/sony-launches-spatial-audio-mic-for-smartphones'
    )
)
INSERT OR IGNORE INTO articles (
  id, canonical_url, title, source_name, published_at, collected_at, brand, model, summary,
  content_type, category, priority, relevance_score, market_pillar, product_family,
  confidence, analysis_status, evidence, podcast_metadata
)
SELECT id, canonical_url, title, source_name, published_at, strftime('%Y-%m-%dT%H:%M:%fZ','now'),
       brand, model, summary, 'New Product', 'Brand & Product', 'Medium', 55, 'Creator Audio',
       'Creator Microphone', 'Unreviewed', 'rules_classified',
       json_array('scope:creator audio product supplement', 'status:' || status_tag, 'verified:2026-12-01'), 0
FROM products
WHERE NOT EXISTS (
  SELECT 1 FROM articles AS existing
  WHERE existing.canonical_url IN (products.editorial_url, products.alternate_url)
    AND existing.relevance_score >= 35
    AND NOT EXISTS (SELECT 1 FROM podcast_episodes AS p WHERE p.article_id = existing.id)
);
