-- 2024/25 zad. 1 (Oracle i Postgres bez zmian)
-- Każda transakcja daje +price sprzedającemu i -price kupującemu (UNION ALL dwóch kierunków).
-- LEFT JOIN + COALESCE: firma bez transakcji ma bilans 0.
SELECT c.name, COALESCE(SUM(x.kwota), 0) bilans
FROM Company c LEFT JOIN (
  SELECT seller firma, price kwota FROM Sales
  UNION ALL
  SELECT buyer, -price FROM Sales) x ON x.firma = c.name
GROUP BY c.name
ORDER BY bilans DESC;
