-- Attribute the organizer's roundup to NAMM TEC Awards in the briefing.
-- A NULL brand lets the briefing display source_name and avoids brand attribution in coverage.
UPDATE articles
SET brand = NULL, category = 'Industry News'
WHERE id = 'follow-up-namm-tec-finalists-2027'
  AND canonical_url = 'https://www.tecawards.org/finalists/?lang=en'
  AND source_name = 'NAMM TEC Awards'
  AND content_type = 'Award Nomination';

WITH news (id, url, alternate_url, title, source, published, brand, model, summary, kind,
           category, score, pillar, family, status, verification_url) AS (
  VALUES
    (
      'xvive-t7-product-202610',
      'https://shop.warwick.de/en/c3-blog/01a17a71aa65715aab1735d27b250c90',
      'https://xvive.com/audio/product/t7-in-ear-monitors/',
      'Xvive T7 hybrid in-ear monitors pair with U4, U45 and U45D',
      'Warwick', '2026-10-26', 'Xvive', 'T7',
      'Warwick introduced the Xvive T7 wired in-ear monitors in an October 26 product announcement. T7 combines a balanced-armature driver with a dynamic driver and can be used with Xvive U4, U45 and U45D wireless monitoring systems.',
      'New Product', 'Brand & Product', 57, 'Professional Audio', 'In-Ear Monitors', 'product_introduction',
      'https://xvive.com/audio/product/t7-in-ear-monitors/'
    ),
    (
      'xvive-p3s-product-202610',
      'https://www.audiotechnology.com/by-brand/xvive-audio/balanced-stereo-bluetooth',
      'https://xvive.com/audio/product/p3s-stereo-bluetooth-audio-receiver/',
      'Xvive P3S brings stereo Bluetooth audio to mixers and powered PA speakers',
      'AudioTechnology', '2026-10-07', 'Xvive', 'P3S',
      'AudioTechnology covered the Xvive P3S stereo Bluetooth audio receiver on October 7. It feeds balanced left and right channels to a mixer or powered speaker system via XLR and mini-XLR outputs.',
      'New Product', 'Brand & Product', 52, 'Professional Audio', 'Bluetooth Audio Receiver', 'product_coverage',
      'https://xvive.com/audio/product/p3s-stereo-bluetooth-audio-receiver/'
    ),
    (
      'xvive-u45d-product-202606',
      'https://www.youtube.com/watch?v=xn-ZhJeDWSs',
      'https://www.audiotechnology.com/by-brand/xvive-audio/stereo-iem-from-xvive',
      'Xvive introduces the U45D stereo wireless in-ear monitoring system',
      'Xvive', '2026-06-08', 'Xvive', 'U45D',
      'Xvive introduced the 5.8 GHz U45D in a June 8 product video. The system accepts two mixer outputs for true stereo monitoring and offers four selectable listening modes.',
      'New Product', 'Brand & Product', 67, 'Professional Audio', 'Wireless IEM', 'product_introduction',
      'https://xvive.com/audio/product/u45d-stereo-in-ear-monitor-wireless-system/'
    ),
    (
      'hollyland-lark-a2-preview-202609',
      'https://www.hollyland.com/?p=3166651',
      'https://www.hollyland.com/product/lark-a2',
      'Hollyland shows the LARK A2 clip-on wireless microphone at IFA 2026',
      'Hollyland', '2026-09-11', 'Hollyland', 'LARK A2',
      'Hollyland reported showing the LARK A2 clip-on wireless microphone at IFA in Berlin. It lists 48 kHz, 24-bit audio, three noise-reduction levels and an 8.5 g transmitter. September 11 is the date of Hollyland''s show recap.',
      'Product Preview', 'Creator Audio', 62, 'Creator Audio', 'Wireless Microphone', 'trade_show_debut',
      'https://www.hollyland.com/product/lark-a2'
    ),
    (
      'sony-ecm-w5-product-202610',
      'https://www.sony.co.uk/presscentre/sony-introduces-the-ecm-w5-wireless-microphone-with-high-resolution-audio-recording-and-stable-connectivity',
      'https://www.newsshooter.com/2026/10/14/sony-ecm-w5-wireless-microphone-system-with-audio-recording/',
      'Sony announces the ECM-W5 wireless microphone for video creators',
      'Sony Press Centre', '2026-10-14', 'Sony', 'ECM-W5',
      'Sony announced the ECM-W5 wireless microphone system with onboard recording and compatibility with select Sony cameras via the Multi Interface Shoe. The press release lists November as the availability window.',
      'New Product', 'Creator Audio', 59, 'Creator Audio', 'Wireless Microphone', 'announced',
      'https://sony.mediaroom.com/2026-10-14-Sony-Electronics-Introduces-the-ECM-W5-Wireless-Microphone-with-High-Resolution-Audio-Recording-and-Stable-Connectivity'
    )
)
INSERT OR IGNORE INTO articles (
  id, canonical_url, title, source_name, published_at, collected_at, brand, model,
  summary, content_type, category, priority, relevance_score, market_pillar, product_family,
  confidence, analysis_status, evidence, podcast_metadata
)
SELECT n.id, n.url, n.title, n.source, n.published, strftime('%Y-%m-%dT%H:%M:%fZ','now'), n.brand, n.model,
       n.summary, n.kind, n.category, 'Medium', n.score, n.pillar, n.family,
       'Unreviewed', 'rules_classified',
       json_array('status:' || n.status, 'source:' || n.url, 'verification:' || n.verification_url), 0
FROM news AS n
WHERE NOT EXISTS (
  SELECT 1 FROM articles AS a
  WHERE a.canonical_url IN (n.alternate_url, n.verification_url)
    AND a.relevance_score >= 35
    AND NOT EXISTS (SELECT 1 FROM podcast_episodes AS p WHERE p.article_id = a.id)
);
