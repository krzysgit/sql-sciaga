-- 2025/26 zad. 3 (Oracle i Postgres bez zmian)
-- „Rozwiązana przez każdego gracza poza autorem” = nie istnieje gracz (≠ autor),
-- który jej nie rozwiązał. Podwójne NOT EXISTS (dzielenie relacji).
-- Zagadka, której autor jest jedynym graczem, przechodzi (warunek pusto spełniony).
SELECT z.id FROM Puzzle z
WHERE NOT EXISTS (
  SELECT 1 FROM Player p WHERE p.name <> z.author AND NOT EXISTS (
    SELECT 1 FROM Challenge c
    WHERE c.puzzle = z.id AND c.receiver = p.name AND c.solved IS NOT NULL));
