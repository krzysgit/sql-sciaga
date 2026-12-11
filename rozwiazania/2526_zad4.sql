-- 2025/26 zad. 4 (Oracle; w Postgresie: WITH RECURSIVE ch ...)
-- ch = ciągi wyzwań: start z każdego wyzwania (len 1), krok: wyzwanie z tą samą
-- zagadką, którego nadawcą jest ostatni adresat. Kończy się, bo po rozwiązaniu nie
-- można dostać tej samej zagadki ponownie (brak cykli).
-- COALESCE: pusta tabela Challenge → 0 (NULL też byłby do obrony).
WITH ch (puzzle, receiver, len) AS (
  SELECT puzzle, receiver, 1 FROM Challenge
  UNION ALL
  SELECT c.puzzle, c.receiver, ch.len + 1
  FROM ch JOIN Challenge c ON c.puzzle = ch.puzzle AND c.sender = ch.receiver)
SELECT COALESCE(MAX(len), 0) najdluzszy FROM ch;
