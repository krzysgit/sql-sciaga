-- 2025/26 zad. 1 (Oracle i Postgres bez zmian)
-- LEFT JOIN z warunkiem solved IS NOT NULL w ON (nie w WHERE!), żeby gracz bez
-- rozwiązanych wyzwań został i dostał AVG(NULL) = NULL.
-- DATE - DATE: w Oracle liczba dni (NUMBER), w Postgresie integer.
SELECT p.name, AVG(c.solved - c.received + 1) sredni_czas
FROM Player p LEFT JOIN Challenge c ON c.receiver = p.name AND c.solved IS NOT NULL
GROUP BY p.name;
