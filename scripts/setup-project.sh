#!/usr/bin/env bash
# GitHub Project für ein Projekt-Repo anlegen (km-SDD-Ablauf). Mehrfach ausführbar: legt nur an, was fehlt.
#
# Nutzung: ./scripts/setup-project.sh owner/repo [--titel "<Titel>"] [--dry-run]
#
# Legt an: Project (Standard-Titel "<repo> – SDD"), Felder Phase, Typ, Bereich, Aufwand; verknüpft das Repo.
# Das eingebaute Feld "Status" bleibt unangetastet (nutzt die Shopify Factory). Board nach "Phase" gruppieren.
# Voraussetzung: gh eingeloggt mit Scope "project" (gh auth refresh -s project).
set -euo pipefail

PHASEN="Anfrage,Spec,Wartet auf Freigabe,Bereit,In Arbeit,Review,Abnahme,Release,Done"
TYPEN="Anfrage,Epic,Feature,Bug,Admin,CR,Entscheidung"
BEREICHE="Theme,App,Admin"
AUFWAENDE="S,M,L"

usage() { echo "Nutzung: setup-project.sh owner/repo [--titel \"<Titel>\"] [--dry-run]" >&2; }

REPO="${1:-}"
[ -n "$REPO" ] && [ "${REPO#*/}" != "$REPO" ] || { usage; exit 1; }
shift
OWNER="${REPO%%/*}"
TITEL="${REPO#*/} – SDD"
DRY_RUN=false
while [ "$#" -gt 0 ]; do
  case "$1" in
    --titel) [ "$#" -ge 2 ] || { usage; exit 1; }; TITEL="$2"; shift 2 ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unbekannte Option: $1" >&2; usage; exit 1 ;;
  esac
done
case "$TITEL" in *\"*|*\\*) echo "Titel darf keine Anführungszeichen oder Backslashes enthalten." >&2; exit 1 ;; esac

if [ "$DRY_RUN" = true ]; then
  echo "Würde anlegen (falls fehlend): Project \"$TITEL\" bei $OWNER"
  echo "  Phase:   $PHASEN"
  echo "  Typ:     $TYPEN"
  echo "  Bereich: $BEREICHE"
  echo "  Aufwand: $AUFWAENDE"
  echo "Würde verknüpfen: $REPO"
  exit 0
fi

NUM="$(gh project list --owner "$OWNER" --limit 100 --format json \
  --jq ".projects[] | select(.title == \"$TITEL\") | .number" | head -n 1)"
if [ -z "$NUM" ]; then
  NUM="$(gh project create --owner "$OWNER" --title "$TITEL" --format json --jq '.number')"
  echo "angelegt: Project #$NUM \"$TITEL\""
else
  echo "vorhanden: Project #$NUM \"$TITEL\""
fi

FELDER="$(gh project field-list "$NUM" --owner "$OWNER" --limit 100 --format json --jq '.fields[].name')"
feld() {
  if printf '%s\n' "$FELDER" | grep -Fxq "$1"; then
    echo "vorhanden: Feld $1"
  else
    gh project field-create "$NUM" --owner "$OWNER" --name "$1" \
      --data-type SINGLE_SELECT --single-select-options "$2" >/dev/null
    echo "angelegt: Feld $1"
  fi
}
feld Phase "$PHASEN"
feld Typ "$TYPEN"
feld Bereich "$BEREICHE"
feld Aufwand "$AUFWAENDE"

if gh project link "$NUM" --owner "$OWNER" --repo "$REPO" >/dev/null 2>&1; then
  echo "verknüpft: $REPO"
else
  echo "Verknüpfung nicht gesetzt (schon verknüpft oder fehlende Rechte): gh project link $NUM --owner $OWNER --repo $REPO" >&2
fi

echo "Fertig. Im Browser: Board-Ansicht nach \"Phase\" gruppieren."
