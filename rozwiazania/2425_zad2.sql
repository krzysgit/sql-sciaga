-- 2024/25 zad. 2 (Oracle i Postgres bez zmian)
-- „Sprzedała każdemu udziałowcowi” = nie istnieje udziałowiec, któremu nic nie sprzedała
-- (podwójne NOT EXISTS). Firma bez udziałowców przechodzi sama.
SELECT c.name
FROM Company c
WHERE NOT EXISTS (
  SELECT 1 FROM Ownership o
  WHERE o.company = c.name AND NOT EXISTS (
    SELECT 1 FROM Sales s WHERE s.seller = c.name AND s.buyer = o.shareholder))
ORDER BY c.name;
