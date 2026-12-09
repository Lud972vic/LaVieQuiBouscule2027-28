#!/usr/bin/env python3
"""Inventaire des chaînes françaises encore en dur dans l'app Flutter.

Usage : python scripts/i18n-inventory.py
Sortie : Docs/TEST/I18N_INVENTORY.md
"""
from __future__ import annotations

import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "app" / "lib"
OUT = ROOT / "Docs" / "TEST" / "I18N_INVENTORY.md"

ACCENTS = re.compile(r"[àâçéèêëîïôûùüÿœ]")
FRENCH = re.compile(
    r"\b(le|la|les|des|du|un|une|et|pour|avec|dans|sur|au|aux|ce|cette|"
    r"vos|votre|nous|vous|est|sont|pas|plus|tout|tous|toute|toutes|"
    r"aucun|aucune|Purger|Annuler|Supprimer|Ouvrir|Fermer|Enregistrer|"
    r"Retour|Refuser|Rejoindre|Inviter|Créer|Ajouter|Modifier|Partager|"
    r"Télécharger|Envoyer|Écouter|Voir|Compte|Profil|Discussion|Discussions|"
    r"Cercle|Cercles|Souvenir|Souvenirs|Transmission|Sécurité|Sauvegarde|"
    r"Administration|Visite|Visites|Automatique|Automatiques|Favoris|"
    r"Rechercher|Choisir|Désigner|Accepter|Actif|Version|Générer|Régénérer|"
    r"Tester|Aide|Erreur|Impossible|Réessayez|Chargement|Envoi|Suppression|"
    r"Création|Modification|Invitation|Invitations|Membre|Membres|"
    r"Propriétaire|Invité|Privé|Accueil|Notifications|Langue|Français|Anglais)\b",
    re.I,
)
TECHNICAL = re.compile(
    r"(^\.\./|^/|^[A-Za-z]:|^https?:|\.dart$|^docker |^powershell |^cd |"
    r"^Get-|^Select-|^schtasks|^supabase |^stripe |^python |^flutter |"
    r"^select |^insert |^update |^delete )",
    re.I,
)


def clean(value: str) -> bool:
    if len(value.strip()) < 3:
        return False
    if TECHNICAL.search(value):
        return False
    return bool(ACCENTS.search(value) or FRENCH.search(value))


def main() -> None:
    rows: dict[str, list[tuple[int, str]]] = defaultdict(list)
    for path in sorted(APP.rglob("*.dart")):
        if "l10n/" in path.as_posix():
            continue
        for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            stripped = line.strip()
            if stripped.startswith(("//", "///", "*", "/*")):
                continue
            for match in re.finditer(r"'([^']*)'|\"([^\"]*)\"", line):
                value = (match.group(1) if match.group(1) is not None else match.group(2)).strip()
                if clean(value):
                    rows[path.relative_to(APP).as_posix()].append((number, value[:160]))

    total = sum(len(items) for items in rows.values())
    lines = [
        "# Inventaire i18n — chaînes françaises restantes",
        "",
        "Généré par `scripts/i18n-inventory.py`.",
        "",
        f"- Occurrences détectées : **{total}**",
        f"- Fichiers concernés : **{len(rows)}**",
        "- Périmètre : chaînes littérales dans `app/lib`, hors fichiers générés `l10n/`.",
        "- Les contenus en base (FAQ, notifications, e-mails) sont listés séparément plus bas.",
        "",
        "## Par fichier",
        "",
        "| Fichier | Occurrences |",
        "|---|---:|",
    ]
    for file, items in sorted(rows.items(), key=lambda kv: (-len(kv[1]), kv[0])):
        lines.append(f"| `{file}` | {len(items)} |")

    lines += [
        "",
        "## Détail par fichier",
        "",
    ]
    for file, items in sorted(rows.items(), key=lambda kv: (-len(kv[1]), kv[0])):
        lines.append(f"### `{file}`")
        for number, value in items:
            lines.append(f"- ligne {number} : `{value}`")
        lines.append("")

    lines += [
        "## Contenus hors code Flutter",
        "",
        "- **FAQ** : questions/réponses stockées dans `public.faq_entries`.",
        "- **Notifications** : titres et corps générés par les triggers SQL.",
        "- **E-mails** : objets/corps des fonctions `notify_legacy_email` et modèles.",
        "- **PDF** : métadonnées et libellés générés par `quill_pdf.dart` / kit de continuité.",
        "",
        "## Ordre de traitement recommandé",
        "",
        "1. Détail de cercle, souvenirs/albums, transmission, Premium.",
        "2. Notifications, recherche, onboarding, écrans d’authentification.",
        "3. Administration secondaire.",
        "4. FAQ, notifications, e-mails et PDF en base.",
        "",
        "## Garde-fou",
        "",
        "Relancer ce script après chaque lot et viser **0 occurrence** hors exceptions documentées.",
        "",
    ]
    OUT.write_text("\n".join(lines), encoding="utf-8")
    print(f"{total} occurrences dans {len(rows)} fichiers -> {OUT}")


if __name__ == "__main__":
    main()
