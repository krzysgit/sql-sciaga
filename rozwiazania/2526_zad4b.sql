-- 2025/26 zad. 4, wersja szybsza (Oracle; w Postgresie: WITH RECURSIVE ciagi ...)
-- Idziemy od KOŃCA ciągu wstecz. Start tylko z wyzwań, których adresat nie przekazał
-- tej zagadki dalej (NOT EXISTS), bo ciąg zaczęty w środku jest zawsze krótszy niż
-- ten sam ciąg liczony od końca. Krok: kto wysłał tę zagadkę obecnemu nadawcy.
-- Złożoność w najgorszym razie ta sama (wszystkie ścieżki), ale dużo mniej wierszy.
WITH ciagi (puzzle, gracz, dlugosc) AS (
  SELECT c.puzzle, c.sender, 1
  FROM Challenge c
  WHERE NOT EXISTS (SELECT 1 FROM Challenge n
                    WHERE n.puzzle = c.puzzle AND n.sender = c.receiver)
  UNION ALL
  SELECT d.puzzle, c.sender, d.dlugosc + 1
  FROM ciagi d JOIN Challenge c ON c.puzzle = d.puzzle AND c.receiver = d.gracz)
SELECT COALESCE(MAX(dlugosc), 0) najdluzszy FROM ciagi;
