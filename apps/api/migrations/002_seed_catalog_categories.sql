-- Safe starter catalog data. No store, merchant, driver or delivery zone is activated by default.
INSERT INTO categories (name_ar, sort_order, is_active)
SELECT seed.name_ar, seed.sort_order, true
FROM (VALUES
  ('مطاعم', 10),
  ('بقالة', 20),
  ('قهوة ومشروبات', 30),
  ('صيدليات', 40),
  ('حلويات ومخبوزات', 50),
  ('خضروات وفواكه', 60)
) AS seed(name_ar, sort_order)
WHERE NOT EXISTS (
  SELECT 1 FROM categories existing WHERE existing.name_ar = seed.name_ar
);
