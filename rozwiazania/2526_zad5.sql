-- 2025/26 zad. 5 (Oracle; w Postgresie: ... - (ROW_NUMBER() OVER (...))::int grp)
-- d = (gracz, dzień), w którym wszystkie otrzymane tego dnia wyzwania rozwiązał tego
--     samego dnia (COUNT(*) = liczba takich, że solved = received; NULL nie liczy się).
-- g = „wyspy”: dla kolejnych dni dzien - numer_kolejny jest stałe.
-- r = długość każdej wyspy; na końcu max dla gracza, 0 gdy brak.
WITH d AS (SELECT receiver, received dzien FROM Challenge
           GROUP BY receiver, received
           HAVING COUNT(*) = COUNT(CASE WHEN solved = received THEN 1 END)),
g AS (SELECT receiver,
             dzien - ROW_NUMBER() OVER (PARTITION BY receiver ORDER BY dzien) grp
      FROM d),
r AS (SELECT receiver, COUNT(*) len FROM g GROUP BY receiver, grp)
SELECT p.name, COALESCE(MAX(r.len), 0) najdluzszy
FROM Player p LEFT JOIN r ON r.receiver = p.name
GROUP BY p.name;
