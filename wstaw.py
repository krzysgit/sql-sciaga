#!/usr/bin/env python3
"""Tabela tekstowa -> INSERT-y SQL.

Użycie:  python3 wstaw.py NAZWA_TABELI [--pg] [--create] < tabela.txt > dane.sql

Wejście: pierwszy wiersz = nazwy kolumn; kolumny rozdzielone tabulatorem, '|', ';',
co najmniej 2 spacjami albo przecinkiem (wykrywane w tej kolejności). Linie z samych
kresek (---+---) są pomijane. Kilka tabel: uruchom osobno dla każdej.
Wartości: liczba -> bez apostrofów, puste/NULL -> NULL, RRRR-MM-DD -> DATE '...',
reszta -> napis ('' w środku podwajane). Kolumna ma jeden typ: jeśli choć jedna
wartość nie jest liczbą, cała kolumna jest napisowa.
"""
import re
import sys

NUM = re.compile(r"^-?\d+(\.\d+)?$")
DAT = re.compile(r"^\d{4}-\d{2}-\d{2}$")


def split(line):
    line = line.strip().strip("|")
    for sep in ("\t", "|", ";"):
        if sep in line:
            return [x.strip() for x in line.split(sep)]
    if re.search(r" {2,}", line):
        return [x.strip() for x in re.split(r" {2,}", line)]
    if "," in line:
        return [x.strip() for x in line.split(",")]
    return line.split()


def empty(v):
    return v is None or v == "" or v.upper() == "NULL"


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not args:
        sys.exit(__doc__)
    tab, pg, create = args[0], "--pg" in sys.argv, "--create" in sys.argv
    lines = [l for l in sys.stdin.read().splitlines() if l.strip() and not re.fullmatch(r"[\s|+\-=:]+", l)]
    head = split(lines[0])
    rows = [split(l) for l in lines[1:]]
    kinds = []
    for i in range(len(head)):
        k = None
        for r in rows:
            v = r[i] if i < len(r) else None
            if empty(v):
                continue
            t = "n" if NUM.match(v) else "d" if DAT.match(v) else "s"
            k = t if k in (None, t) else "s"
        kinds.append(k or "s")

    def lit(v, k):
        if empty(v):
            return "NULL"
        if k == "n":
            return v
        if k == "d":
            return f"DATE '{v}'"
        v = re.sub(r"^'(.*)'$", r"\1", v)
        return "'" + v.replace("'", "''") + "'"

    if create:
        ty = {"n": "NUMERIC" if pg else "NUMBER", "d": "DATE", "s": "VARCHAR(100)" if pg else "VARCHAR2(100)"}
        print(f"CREATE TABLE {tab} (")
        print(",\n".join(f"  {h} {ty[k]}" for h, k in zip(head, kinds)))
        print(");")
    for r in rows:
        vals = [lit(r[i] if i < len(r) else None, k) for i, k in enumerate(kinds)]
        print(f"INSERT INTO {tab} VALUES ({', '.join(vals)});")


main()
