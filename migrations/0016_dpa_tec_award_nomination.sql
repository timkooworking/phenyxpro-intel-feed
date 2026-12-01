-- One brand announcement and two confirmed finalist entries.
-- Keep current coverage when an equivalent article is already visible in Market News.
INSERT OR IGNORE INTO articles (
  id, canonical_url, title, source_name, published_at, collected_at, brand, model,
  summary, content_type, category, priority, relevance_score, market_pillar, product_family,
  confidence, analysis_status, evidence, podcast_metadata
)
SELECT
  'dpa-2027-tec-awards-dual-nomination',
  'https://www.dpagan.com/dpa-microphones-earns-2027-namm-tec-award-noms-for-4097-core-choir-mic-and-n-series-digital-wireless',
  'DPA Microphones has two 2027 NAMM TEC Awards finalists',
  'D Pagan Communications', '2026-11-30T15:03:54.000Z', strftime('%Y-%m-%dT%H:%M:%fZ','now'),
  'DPA Microphones', '4097 CORE+ Choir Microphone / N-Series Digital Wireless',
  'The TEC Awards finalist list includes DPA''s 4097 CORE+ Choir Microphone in Microphones – Sound Reinforcement and its N-Series Digital Wireless system in Wireless Technology. DPA''s supercardioid choir mic and digital wireless platform were covered in the same brand announcement. The entries are nominations.',
  'Award Nomination', 'Brand & Product', 'Medium', 55, 'Professional Audio',
  'Sound Reinforcement Microphone / Digital Wireless', 'Unreviewed', 'rules_classified',
  json_array(
    'status:finalist',
    'event:NAMM TEC Awards 2027',
    'organizer verification:https://www.tecawards.org/finalists/?lang=en',
    'press pickup:https://ravepubs.com/dpa-microphones-named-as-finalist-for-two-namm-tec-awards-for-outstanding-technical-achievement/',
    'press pickup:https://www.svconline.com/the-wire/dpa-microphones-earns-2027-namm-tec-award-noms-for-4097-core-choir-mic-and-n-series-digital-wireless',
    'press pickup:https://www.mixonline.com/the-wire/dpa-microphones-earns-2027-namm-tec-award-noms-for-4097-core-choir-mic-and-n-series-digital-wireless'
  ), 0
WHERE NOT EXISTS (
  SELECT 1 FROM articles AS a
  WHERE a.canonical_url IN (
    'https://ravepubs.com/dpa-microphones-named-as-finalist-for-two-namm-tec-awards-for-outstanding-technical-achievement/',
    'https://www.svconline.com/the-wire/dpa-microphones-earns-2027-namm-tec-award-noms-for-4097-core-choir-mic-and-n-series-digital-wireless',
    'https://www.mixonline.com/the-wire/dpa-microphones-earns-2027-namm-tec-award-noms-for-4097-core-choir-mic-and-n-series-digital-wireless'
  )
    AND a.relevance_score >= 35
    AND NOT EXISTS (SELECT 1 FROM podcast_episodes AS p WHERE p.article_id = a.id)
);
