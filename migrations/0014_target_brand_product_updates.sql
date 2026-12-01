-- Selected target-brand product milestones verified on 2026-12-01.
-- Dates refer to the linked announcement or report, not to the date of import.
WITH products(id, canonical_url, title, source_name, published_at, brand, model, summary,
              content_type, status_tag, relevance_score, market_pillar, product_family) AS (
  VALUES
    (
      'target-product-maono-pd500w-202611',
      'https://www.newsshooter.com/2026/11/09/maono-pd500w-2-4ghz-wireless-microphone-with-usb-c-and-xlr-connectivity-built-in-recording/',
      'Maono PD500W: retail availability reported',
      'Newsshooter Audio', '2026-11-10T00:45:27.000Z', 'Maono', 'PD500W',
      'Newsshooter reported that the PD500W was available from Maono. The hybrid microphone supports 2.4 GHz wireless audio, USB-C, XLR and onboard recording. The product had previously been offered through crowdfunding.',
      'Availability Update', 'retail_available_reported', 55, 'Creator Audio', 'Creator Microphone'
    ),
    (
      'target-product-fifine-canton-fair-202610',
      'https://fifinemicrophone.com/en-ca/blogs/news/fifine-at-the-140th-canton-fair',
      'FIFINE previews AMX3, TK1, M12 and SC9 at the Canton Fair',
      'FIFINE Official', '2026-10-17', 'FIFINE', 'AMX3 / TK1 / M12 / SC9',
      'FIFINE listed the AMX3, TK1 and M12 microphones and the SC9 audio mixer among the gear it presented at the 140th Canton Fair. Its announcement did not give retail availability for these models.',
      'Product Preview', 'trade_show_preview', 45, 'Creator Audio', 'Microphones & Audio Mixer'
    ),
    (
      'target-product-hollyland-lark-m3-202609',
      'https://www.prnewswire.com/news-releases/hollyland-introduces-lark-m3-a-flexible--scalable-wireless-audio-system-for-multi-person-and-multi-camera-production-302883264.html',
      'Hollyland LARK M3: wireless audio system announced',
      'Hollyland via PR Newswire', '2026-09-22T13:00:00.000Z', 'Hollyland', 'LARK M3',
      'Hollyland announced the LARK M3 wireless audio system for multi-person, multi-camera production and listed seven available configurations, including separate transmitters and receivers.',
      'New Product', 'announced', 55, 'Creator Audio', 'Wireless Microphone System'
    ),
    (
      'target-product-sennheiser-spectera-skm-202609',
      'https://newsroom.sennheiser.com/sennheisers-spectera-skm-handheld-transmitter-is-now-shipping',
      'Sennheiser Spectera SKM: handheld transmitter now shipping',
      'Sennheiser Newsroom', '2026-09-10', 'Sennheiser', 'Spectera SKM',
      'Sennheiser reported that the Spectera SKM handheld transmitter had started shipping. The transmitter uses the Spectera wideband wireless platform and comes in UHF and 1.4 GHz versions.',
      'Availability Update', 'shipping', 55, 'Professional Audio', 'Wireless Microphone System'
    )
)
INSERT OR IGNORE INTO articles (
  id, canonical_url, title, source_name, published_at, collected_at, brand, model,
  summary, content_type, category, priority, relevance_score, market_pillar,
  product_family, confidence, analysis_status, evidence, podcast_metadata
)
SELECT id, canonical_url, title, source_name, published_at, strftime('%Y-%m-%dT%H:%M:%fZ','now'),
       brand, model, summary, content_type, 'Brand & Product',
       CASE WHEN relevance_score >= 55 THEN 'Medium' ELSE 'Low' END, relevance_score,
       market_pillar, product_family, 'Unreviewed', 'rules_classified',
       json_array('scope:priority brand product updates', 'status:' || status_tag, 'verified:2026-12-01'), 0
FROM products;
