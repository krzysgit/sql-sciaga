-- 2025/26 zad. 2 (Oracle i Postgres bez zmian)
-- m = minimalny czas rozwiązania każdej zagadki; potem wszystkie z maksymalnym
-- (porównanie z MAX daje remisy, FETCH FIRST 1 ROW by je zgubił).
WITH m AS (SELECT puzzle, MIN(solved - received + 1) t
           FROM Challenge WHERE solved IS NOT NULL GROUP BY puzzle)
SELECT puzzle FROM m WHERE t = (SELECT MAX(t) FROM m);
