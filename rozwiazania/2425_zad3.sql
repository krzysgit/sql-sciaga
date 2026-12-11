-- 2024/25 zad. 3 (Oracle i Postgres bez zmian)
-- k: zakupy każdej firmy z numerem w rankingu cen (rn) i sumą wszystkich wydatków (total).
-- Warunek: 3 najdroższe zakupy >= 90% wydatków. Przy remisach cen ROW_NUMBER wybiera
-- dowolne z równych, ale suma jest ta sama. Firma bez zakupów: 0 >= 0, więc przechodzi.
WITH k AS (
  SELECT buyer, price,
         ROW_NUMBER() OVER (PARTITION BY buyer ORDER BY price DESC) rn,
         SUM(price) OVER (PARTITION BY buyer) total
  FROM Sales)
SELECT c.name
FROM Company c LEFT JOIN k ON k.buyer = c.name
GROUP BY c.name
HAVING COALESCE(SUM(CASE WHEN k.rn <= 3 THEN k.price END), 0) >= 0.9 * COALESCE(MAX(k.total), 0)
ORDER BY c.name;
