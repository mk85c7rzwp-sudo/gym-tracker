#!/usr/bin/env python3
"""Exporte la bibliothèque d'exercices Swift (GymCore) en JSON pour l'app web.

Source unique de vérité : Packages/GymCore/Sources/GymCore/Library/ExerciseCatalog+*.swift
Sortie : web/src/data/catalog.json (valeurs explicites seulement ; l'app web calcule les
valeurs par défaut avec les mêmes règles que GymCore).
Usage : python3 scripts/export_catalog_json.py
"""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / "Packages/GymCore/Sources/GymCore/Library"
FILES = ["ExerciseCatalog+UpperBody.swift", "ExerciseCatalog+LowerBody.swift", "ExerciseCatalog+CoreAndConditioning.swift"]
REST = {"seconds30": 30, "minute1": 60, "minute1_30": 90, "minutes2": 120, "minutes2_30": 150,
        "minutes3": 180, "minutes3_30": 210, "minutes4": 240}


def calls(source):
    """Retourne le texte des arguments de chaque appel e(...)."""
    i = 0
    while True:
        i = source.find('e("', i)
        if i < 0:
            return
        j, depth, in_str = i + 2, 1, False
        while depth:
            c = source[j]
            if in_str:
                if c == "\\":
                    j += 1
                elif c == '"':
                    in_str = False
            elif c == '"':
                in_str = True
            elif c in "([":
                depth += 1
            elif c in ")]":
                depth -= 1
            j += 1
        yield source[i + 2:j - 1]
        i = j


def split_args(text):
    args, depth, in_str, cur = [], 0, False, ""
    for k, c in enumerate(text):
        if in_str:
            cur += c
            if c == '"' and text[k - 1] != "\\":
                in_str = False
            continue
        if c == '"':
            in_str = True
        elif c == "[":
            depth += 1
        elif c == "]":
            depth -= 1
        if c == "," and depth == 0:
            args.append(cur.strip())
            cur = ""
        else:
            cur += c
    if cur.strip():
        args.append(cur.strip())
    return args


def strings(text):
    return [json.loads(f'"{s}"') for s in re.findall(r'"((?:[^"\\]|\\.)*)"', text)]


def enum_list(text):
    return re.findall(r"\.(\w+)", text)


definitions = []
for name in FILES:
    for raw in calls((LIB / name).read_text(encoding="utf-8")):
        args = split_args(raw)
        d = {
            "id": strings(args[0])[0],
            "name": strings(args[1])[0],
            "primaryMuscle": args[2].lstrip("."),
            "secondaryMuscles": enum_list(args[3]),
            "equipment": args[4].lstrip("."),
            "movement": args[5].lstrip("."),
        }
        for arg in args[6:]:
            key, value = [p.strip() for p in arg.split(":", 1)]
            if key == "tracking":
                d["tracking"] = value.lstrip(".")
            elif key == "uni":
                d["isUnilateral"] = value == "true"
            elif key == "rest":
                d["restSeconds"] = REST[value.lstrip(".")]
            elif key == "inc":
                d["weightIncrement"] = float(value)
            elif key == "aka":
                d["aliases"] = strings(value)
            elif key == "cue":
                d["instructions"] = strings(value)[0]
            else:
                raise SystemExit(f"Argument inconnu {key} dans {d['id']}")
        definitions.append(d)

version = int(re.search(r"public static let version = (\d+)", (LIB / "ExerciseCatalog.swift").read_text()).group(1))
out = ROOT / "web/src/data/catalog.json"
out.write_text(json.dumps({"version": version, "exercises": definitions}, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
print(f"{len(definitions)} exercices (version {version}) → {out.relative_to(ROOT)}")
