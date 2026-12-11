-- 2024/25 zad. 5 (Oracle; w Postgresie: WITH RECURSIVE zal ...)
-- zal(firma, od): firma jest zależna od „od”. Start: każda od siebie. Krok: jeśli firma
-- zależy od „od” i jest udziałowcem o.company, to o.company też zależy od „od”.
-- Kończy się, bo udziały nie mają cykli.
-- w: transakcje, których obie strony zależą od wspólnej firmy (DISTINCT, bo wspólnych
-- firm może być kilka). Brak transakcji: SUM(price) = NULL, wynik NULL (bez dzielenia przez 0).
WITH zal (firma, od) AS (
  SELECT name, name FROM Company
  UNION ALL
  SELECT o.company, z.od
  FROM zal z JOIN Ownership o ON o.shareholder = z.firma),
w AS (
  SELECT DISTINCT s.id
  FROM Sales s
  JOIN zal a ON a.firma = s.seller
  JOIN zal b ON b.firma = s.buyer AND b.od = a.od)
SELECT 100 * SUM(CASE WHEN w.id IS NOT NULL THEN s.price ELSE 0 END) / SUM(s.price) procent
FROM Sales s LEFT JOIN w ON w.id = s.id;
