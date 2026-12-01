-- Backfill four product announcements and one targeted finalist roundup.
WITH news (id, url, alternate_url, title, source, published, brand, model,
           summary, kind, score, pillar, family, status, evidence_url) AS (
  VALUES
    (
      'follow-up-fifine-tk1-202611',
      'https://fifinemicrophone.com/blogs/news/fifine-launches-the-tk1-wireless-usb-xlr-microphone',
      'https://xlrmag.com/story/fifine-launches-the-tk1-wireless-microphone-first-wireless-m-16c12f/',
      'FIFINE launches the TK1 wireless, USB and XLR dynamic microphone',
      'FIFINE Official', '2026-11-12', 'FIFINE', 'TK1',
      'FIFINE announced the TK1 dynamic microphone with wireless, USB-C and XLR connectivity. The launch follows the October Canton Fair preview.',
      'New Product', 68, 'Creator Audio', 'Wireless Microphone', 'launched',
      'https://fifinemicrophone.com/blogs/news'
    ),
    (
      'follow-up-fifine-amx3-202611',
      'https://fifinemicrophone.com/blogs/news/fifine-introduces-amx3-dynamic-microphone',
      NULL,
      'FIFINE introduces the AMX3 USB-C and XLR dynamic microphone',
      'FIFINE Official', '2026-11-12', 'FIFINE', 'AMX3',
      'FIFINE introduced the AMX3 dynamic cardioid microphone for creators. The microphone has USB-C and XLR outputs, plus hardware controls for low cut and midrange boost. It was previewed at the October Canton Fair.',
      'New Product', 64, 'Creator Audio', 'Creator Microphone', 'announced',
      'https://fifinemicrophone.com/blogs/news'
    ),
    (
      'follow-up-shure-mv360-202611',
      'https://info.shure.com/en-GB/newsroom/shure-launches-mv360-and-previews-mv360-plus-spatial-audio-microphones',
      'https://www.mixonline.com/technology/news-products/shure-mv360-spatial-audio-microphone-debuts',
      'Shure releases the MV360 and previews the MV360+ spatial audio microphone',
      'Shure Newsroom', '2026-11-17', 'Shure', 'MV360 / MV360+',
      'Shure made the USB-C MV360 spatial audio microphone available on November 17. In the same announcement it previewed the MV360+, which adds onboard 32-bit float recording and was scheduled for early 2027.',
      'New Product', 67, 'Creator Audio', 'Spatial Audio Microphone', 'release_and_preview',
      'https://www.mixonline.com/technology/news-products/shure-mv360-spatial-audio-microphone-debuts'
    ),
    (
      'follow-up-elgato-wave-go-202610',
      'https://www.elgato.com/it/en/explorer/products/wave/wave-go-broadcast-quality-wireless-microphone/',
      'https://www.windowscentral.com/accessories/microphones/elgato-introduces-wave-go',
      'Elgato introduces Wave Go, its first wireless microphone',
      'Elgato Explorer', '2026-10-13', 'Elgato', 'Wave Go',
      'Elgato introduced Wave Go, a wireless mic that can be clipped onto clothing or fitted into a handheld grip. The transmitter sends audio to a USB-C receiver. October 13 is the date on Elgato''s introduction.',
      'New Product', 54, 'Creator Audio', 'Wireless Microphone', 'announced',
      'https://help.elgato.com/hc/en-us/articles/51888094897553-Elgato-Wave-Link-3-4-macOS-Release-Notes'
    ),
    (
      'follow-up-namm-tec-finalists-2027',
      'https://www.tecawards.org/finalists/?lang=en',
      NULL,
      'Shure, Wisycom and Sennheiser products named 2027 NAMM TEC Awards finalists',
      'NAMM TEC Awards', '2026-09-16', 'Shure / Wisycom / Sennheiser', 'SLX-D+ / MPR60 / AMBEO on Neumann MT 48',
      'Shure SLX-D+ and Wisycom MPR60 are finalists in Wireless Technology. Sennheiser''s AMBEO 2-Channel Spatial Audio Live Broadcast Renderer on Neumann MT 48 is a finalist in Signal Processing Hardware. The organizer''s calendar lists September 16 for the finalist announcement.',
      'Award Nomination', 55, 'Professional Audio', 'Wireless / Signal Processing', 'finalist',
      'https://www.tecawards.org/faq/'
    )
)
INSERT OR IGNORE INTO articles (
  id, canonical_url, title, source_name, published_at, collected_at, brand, model,
  summary, content_type, category, priority, relevance_score, market_pillar, product_family,
  confidence, analysis_status, evidence, podcast_metadata
)
SELECT n.id, n.url, n.title, n.source, n.published, strftime('%Y-%m-%dT%H:%M:%fZ','now'), n.brand, n.model,
       n.summary, n.kind, 'Brand & Product', 'Medium', n.score, n.pillar, n.family,
       'Unreviewed', 'rules_classified',
       json_array('status:' || n.status, 'source:' || n.url, 'verification:' || n.evidence_url), 0
FROM news AS n
WHERE NOT EXISTS (
  SELECT 1 FROM articles AS a
  WHERE a.canonical_url = n.alternate_url
    AND a.relevance_score >= 35
    AND NOT EXISTS (SELECT 1 FROM podcast_episodes AS p WHERE p.article_id = a.id)
);
