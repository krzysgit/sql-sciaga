#!/usr/bin/env bash
# Kolorowanie składni Oracle w VS Code (osobno od lab.sh; uruchom tylko, jeśli chcesz):
#
#   bash vscode.sh
#
# 1. instaluje rozszerzenie "Oracle PL/SQL" (xyz.plsql-language), jeśli go nie ma;
# 2. w Preferences (User settings.json) ustawia  "files.associations": {"*.sql": "plsql"},
#    żeby pliki .sql otwierały się jako PL/SQL. Inne ustawienia zostają; kopia zapasowa: settings.json.bak.
set -uo pipefail
EXT=xyz.plsql-language
command -v code >/dev/null || { echo "Brak polecenia 'code' (VS Code)."; exit 1; }

if code --list-extensions 2>/dev/null | grep -qix "$EXT"; then
  echo "Rozszerzenie $EXT już jest."
elif code --install-extension "$EXT" >/dev/null 2>&1 || { sleep 2; code --install-extension "$EXT" >/dev/null 2>&1; }; then
  echo "Zainstalowano $EXT."
else
  echo "Nie udało się zainstalować $EXT (sieć?). W VS Code: Ctrl+Shift+X, wpisz 'Oracle PL/SQL', Install."
  exit 1
fi

# katalog ustawień użytkownika: zwykły VS Code albo snap/flatpak/OSS
for d in "$HOME/.config/Code/User" "$HOME/.config/Code - OSS/User" "$HOME/.config/VSCodium/User"; do
  [ -d "$d" ] && break
done
[ -d "$d" ] || d="$HOME/.config/Code/User"
mkdir -p "$d"
S="$d/settings.json"

python3 - "$S" <<'PY'
import json, re, shutil, sys, os
s = sys.argv[1]
txt = open(s).read() if os.path.exists(s) else ""
if txt.strip():
    shutil.copy(s, s + ".bak")
    # settings.json może mieć komentarze i przecinki na końcu (JSONC)
    czyste = re.sub(r'("(?:\\.|[^"\\])*")|//[^\n]*|/\*.*?\*/', lambda m: m.group(1) or "", txt, flags=re.S)
    czyste = re.sub(r",(\s*[}\]])", r"\1", czyste)
    try:
        d = json.loads(czyste)
    except Exception as e:
        print("Nie umiem odczytać", s, "(", e, ")")
        print('Dopisz ręcznie (Ctrl+Shift+P → "Preferences: Open User Settings (JSON)"):')
        print('  "files.associations": { "*.sql": "plsql" }')
        sys.exit(1)
else:
    d = {}
d.setdefault("files.associations", {})["*.sql"] = "plsql"
json.dump(d, open(s, "w"), indent=2, ensure_ascii=False)
print("Ustawiono w", s, ': "files.associations": {"*.sql": "plsql"}' + (" (kopia: settings.json.bak)" if txt.strip() else ""))
PY

echo
echo "Gotowe. Jeśli VS Code był otwarty: Ctrl+Shift+P → 'Developer: Reload Window'."
echo "Sprawdzenie: otwórz zad1.sql, w prawym dolnym rogu ma być 'PL/SQL' (kliknij, żeby zmienić język ręcznie)."
