#!/usr/bin/env python3
"""Génère docs/EXERCISE_LIBRARY.md à partir des fichiers ExerciseCatalog+*.swift."""
import re
from collections import OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / "Packages/GymCore/Sources/GymCore/Library"

MUSCLES = OrderedDict([
    ("chest", "Pectoraux"), ("back", "Dos"), ("shoulders", "Épaules"), ("biceps", "Biceps"),
    ("triceps", "Triceps"), ("forearms", "Avant-bras"), ("traps", "Trapèzes"), ("neck", "Cou"),
    ("abs", "Abdominaux"), ("obliques", "Obliques"), ("lowerBack", "Lombaires"), ("quads", "Quadriceps"),
    ("hamstrings", "Ischio-jambiers"), ("glutes", "Fessiers"), ("adductors", "Adducteurs"),
    ("abductors", "Abducteurs"), ("calves", "Mollets"), ("fullBody", "Corps entier"), ("cardio", "Cardio"),
])
EQUIPMENT = {
    "bodyweight": "Poids du corps", "barbell": "Barre", "ezBar": "Barre EZ", "dumbbell": "Haltères",
    "kettlebell": "Kettlebell", "cable": "Poulie", "machine": "Machine guidée", "smithMachine": "Smith machine",
    "band": "Élastique", "suspension": "TRX / sangles", "bench": "Banc", "pullUpBar": "Barre de traction",
    "medicineBall": "Medicine ball", "cardioMachine": "Appareil cardio", "other": "Autre",
}
MOVEMENTS = {
    "horizontalPush": "Poussée horizontale", "verticalPush": "Poussée verticale",
    "horizontalPull": "Tirage horizontal", "verticalPull": "Tirage vertical", "squat": "Squat",
    "hinge": "Hip hinge", "lunge": "Fente", "elbowFlexion": "Flexion du coude",
    "elbowExtension": "Extension du coude", "shoulderRaise": "Élévation d'épaule", "isolation": "Isolation",
    "core": "Gainage", "locomotion": "Locomotion", "cardio": "Cardio", "mobility": "Mobilité",
}
PATTERN = re.compile(r'e\("([^"]+)", "([^"]+)", \.(\w+), \[([^\]]*)\], \.(\w+), \.(\w+)(.*?)\),?\n(?=\s*(?:e\(|\]|//))', re.S)

FILES = ["ExerciseCatalog+UpperBody.swift", "ExerciseCatalog+LowerBody.swift", "ExerciseCatalog+CoreAndConditioning.swift"]
source = "".join((LIB / name).read_text(encoding="utf-8") for name in FILES)
rows = []
for match in PATTERN.finditer(source):
    ident, name, primary, secondary, equipment, movement, rest = match.groups()
    unilateral = "uni: true" in rest
    rows.append((ident, name, primary, equipment, movement, unilateral))

lines = [
    "# Bibliothèque d'exercices intégrée",
    "",
    f"{len(rows)} exercices. Fichier généré par `scripts/generate_library_doc.py` à partir de "
    "`Packages/GymCore/Sources/GymCore/Library` — ne pas modifier à la main.",
    "",
]
for key, label in MUSCLES.items():
    items = [r for r in rows if r[2] == key]
    if not items:
        continue
    lines += [f"## {label} ({len(items)})", "", "| Exercice | Équipement | Catégorie | Identifiant |", "|---|---|---|---|"]
    for ident, name, _, equipment, movement, unilateral in items:
        suffix = " · unilatéral" if unilateral else ""
        lines.append(f"| {name}{suffix} | {EQUIPMENT[equipment]} | {MOVEMENTS[movement]} | `{ident}` |")
    lines.append("")

(ROOT / "docs/EXERCISE_LIBRARY.md").write_text("\n".join(lines), encoding="utf-8")
print(f"{len(rows)} exercices écrits dans docs/EXERCISE_LIBRARY.md")
