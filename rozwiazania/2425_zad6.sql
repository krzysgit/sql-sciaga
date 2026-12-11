-- 2024/25 zad. 6 (Oracle; w Postgresie: WITH RECURSIVE bil AS ...)
-- prze(firma, kwota): kwoty, które trafiają do firmy. Start: własny bilans.
-- Krok: kwota trafiająca do o.company przechodzi dalej do jej udziałowca w proporcji fraction.
-- Suma kwot = wszystko, co firma dostała (z bilansem). Zysk = to, co jej zostaje po
-- przekazaniu udziałowcom: suma * (1 - suma udziałów w tej firmie).
WITH bil AS (
  SELECT c.name, COALESCE(SUM(x.kwota), 0) bilans
  FROM Company c LEFT JOIN (
    SELECT seller firma, price kwota FROM Sales
    UNION ALL
    SELECT buyer, -price FROM Sales) x ON x.firma = c.name
  GROUP BY c.name),
prze (firma, kwota) AS (
  SELECT name, bilans FROM bil
  UNION ALL
  SELECT o.shareholder, p.kwota * o.fraction
  FROM prze p JOIN Ownership o ON o.company = p.firma),
rozdane AS (SELECT company, SUM(fraction) f FROM Ownership GROUP BY company)
SELECT p.firma, SUM(p.kwota) * (1 - COALESCE(MAX(r.f), 0)) zysk
FROM prze p LEFT JOIN rozdane r ON r.company = p.firma
GROUP BY p.firma
ORDER BY zysk DESC;
