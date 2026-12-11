-- 2024/25 zad. 4 (Oracle i Postgres bez zmian)
-- „Kolejny względem ceny” = następny na liście zakupów posortowanej malejąco po cenie (LEAD).
-- Ostatni zakup ma nast = NULL, więc warunek jest fałszywy (kolejny musi istnieć).
-- COUNT(CASE …) + LEFT JOIN: firma bez takich zakupów ma 0.
WITH k AS (
  SELECT buyer, price,
         LEAD(price) OVER (PARTITION BY buyer ORDER BY price DESC) nast
  FROM Sales)
SELECT c.name, COUNT(CASE WHEN k.price >= 2 * k.nast THEN 1 END) ile
FROM Company c LEFT JOIN k ON k.buyer = c.name
GROUP BY c.name
ORDER BY ile DESC;
