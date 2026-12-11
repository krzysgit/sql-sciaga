#!/usr/bin/env bash
# Przygotowanie środowiska na klasówkę z SQL (Oracle, sqlplus) na komputerze w labie.
#
#   bash lab.sh "Imię Nazwisko" 123456 [liczba_zadań]      (domyślnie 5 zadań, grupa 8)
#
# Tworzy ~/klasowka z plikami:
#   zad1.sql … zadN.sql   szablony z nagłówkiem (istniejących NIE nadpisuje)
#   start.sql             ustawienia sqlplus (uruchamiany automatycznie przez ./ora)
#   wszystkie.sql         @wszystkie = uruchom po kolei wszystkie zadN.sql
#   czysc.sql             @czysc = usuń WSZYSTKIE tabele z konta (przed ponownym ładowaniem danych)
#   ora                   ./ora = wejście do sqlplus z rlwrap i start.sql
#   .vscode/settings.json kolorowanie Oracle w VS Code (jeśli jest `code`; instaluje rozszerzenie xyz.plsql-language)
set -euo pipefail
IMIE=${1:-"Imię Nazwisko"}
INDEKS=${2:-"nr indeksu"}
N=${3:-5}
GRUPA=8
K=~/klasowka
mkdir -p "$K"
cd "$K"

for i in $(seq 1 "$N"); do
  if [ ! -e "zad$i.sql" ]; then
    printf -- "-- %s, %s, grupa lab. %s, zadanie %s\n-- Baza: Oracle\n\n" "$IMIE" "$INDEKS" "$GRUPA" "$i" > "zad$i.sql"
  fi
done

cat > start.sql <<'EOF'
-- ustawienia sqlplus na klasówkę (wczytaj: @start)
SET LINESIZE 250
SET PAGESIZE 200
SET DEFINE OFF
SET SQLBLANKLINES ON
SET FEEDBACK ON
SET NULL '(null)'
SET TAB OFF
SET TRIMOUT ON
SET NUMWIDTH 15
ALTER SESSION SET NLS_DATE_FORMAT = 'YYYY-MM-DD';
PROMPT start.sql: gotowe. @plik = wykonaj plik, / = powtórz ostatnie, exit = wyjście
EOF

{
  echo "-- @wszystkie: wykonuje po kolei wszystkie zadania"
  for i in $(seq 1 "$N"); do
    echo "PROMPT"
    echo "PROMPT ===================== ZADANIE $i ====================="
    echo "@zad$i"
    echo "."
    echo "PROMPT (jeśli wyżej nie ma wyniku ani błędu: w zad$i.sql brakuje ';' na końcu, po ';' jest komentarz albo plik jest pusty)"
  done
} > wszystkie.sql

cat > czysc.sql <<'EOF'
-- @czysc: usuwa WSZYSTKIE tabele z Twojego konta Oracle (nieodwracalnie)
BEGIN
  FOR t IN (SELECT table_name FROM user_tables) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE "' || t.table_name || '" CASCADE CONSTRAINTS PURGE';
  END LOOP;
END;
/
SELECT COUNT(*) AS zostalo_tabel FROM user_tables;
EOF

cat > ora <<'EOF'
#!/usr/bin/env bash
# ./ora  → sqlplus z historią (strzałki, Ctrl+R) i ustawieniami ze start.sql
cd ~/klasowka
if command -v rlwrap >/dev/null; then
  exec rlwrap -ir sqlplus "${1:-$USER}" @start
else
  exec sqlplus "${1:-$USER}" @start
fi
EOF
chmod +x ora

# VS Code: kolorowanie składni Oracle (wbudowane kolorowanie SQL działa i bez tego)
if command -v code >/dev/null; then
  if code --install-extension xyz.plsql-language >/dev/null 2>&1; then
    mkdir -p .vscode
    [ -e .vscode/settings.json ] || cat > .vscode/settings.json <<'EOF2'
{
  "files.associations": { "*.sql": "plsql" },
  "files.autoSave": "afterDelay",
  "editor.wordWrap": "off",
  "editor.renderWhitespace": "boundary"
}
EOF2
    echo "VS Code: zainstalowano kolorowanie Oracle (xyz.plsql-language). Otwórz:  code ~/klasowka"
  else
    echo "VS Code: nie udało się zainstalować rozszerzenia (sieć?). Wbudowane kolorowanie SQL i tak działa."
  fi
fi

echo "Gotowe: $K"
ls -1 "$K"
echo
echo "Dalej:"
echo "  1. Zapisz plik z danymi z Moodle'a do $K (np. dane.sql)."
echo "  2. cd $K && ./ora          (hasło do Oracle; w VS Code: code ~/klasowka, terminal Ctrl+\`)"
echo "  3. W sqlplus:  @dane       potem  @zad1  albo  @wszystkie"
