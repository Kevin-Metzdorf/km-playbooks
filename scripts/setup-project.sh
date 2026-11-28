#!/usr/bin/env bash
# GitHub Project für ein Projekt-Repo anlegen (km-SDD-Ablauf). Mehrfach ausführbar: legt nur an, was fehlt.
#
# Nutzung: ./scripts/setup-project.sh owner/repo [--titel "<Titel>"] [--dry-run]
#
# Legt an: Project (Standard-Titel "<repo> – SDD"), Phasen als Spalten im eingebauten Feld "Status",
# Felder Typ, Bereich, Aufwand; verknüpft das Repo. Die Shopify Factory ergänzt in "Status" später nur ihre
# zusätzlichen Spalten (gleiche Namen für Bereit, In Arbeit, Review, Abnahme, Done).
# Voraussetzung: gh eingeloggt mit Scope "project" (gh auth refresh -s project), python3.
set -euo pipefail

# Phase:Farbe (Farben laut GitHub-Projects-API)
PHASEN="Anfrage:GRAY,Spec:BLUE,Wartet auf Freigabe:YELLOW,Bereit:PURPLE,In Arbeit:ORANGE,Review:PINK,Abnahme:BLUE,Release:GREEN,Done:GREEN"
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
  echo "  Status:  ${PHASEN//:[A-Z]*([A-Z])/}"
  echo "  Typ:     $TYPEN"
  echo "  Bereich: $BEREICHE"
  echo "  Aufwand: $AUFWAENDE"
  echo "Würde verknüpfen: $REPO"
  exit 0
fi

NUM="$(gh project list --owner "$OWNER" --limit 100 --format json \
  --jq ".projects[] | select(.title == \"$TITEL\") | .number" | head -n 1)"
NEU=false
if [ -z "$NUM" ]; then
  NUM="$(gh project create --owner "$OWNER" --title "$TITEL" --format json --jq '.number')"
  NEU=true
  echo "angelegt: Project #$NUM \"$TITEL\""
else
  echo "vorhanden: Project #$NUM \"$TITEL\""
fi

# Phasen in "Status": neues Project → Optionen ersetzen (Todo/In Progress entfallen);
# vorhandenes Project → nur fehlende Phasen ergänzen, vorhandene Optionen (mit ID) bleiben.
STATUS_ID="$(gh project field-list "$NUM" --owner "$OWNER" --limit 100 --format json \
  --jq '.fields[] | select(.name == "Status") | .id')"
[ -n "$STATUS_ID" ] || { echo "Feld Status nicht gefunden." >&2; exit 1; }
VORHANDEN="$(gh api graphql -f query="query { node(id: \"$STATUS_ID\") { ... on ProjectV2SingleSelectField { options { id name color description } } } }" \
  --jq '.data.node.options')"
MUTATION="$(PHASEN="$PHASEN" NEU="$NEU" VORHANDEN="$VORHANDEN" STATUS_ID="$STATUS_ID" python3 - <<'PY'
import json, os
vorhanden = json.loads(os.environ["VORHANDEN"] or "[]")
phasen = [p.rsplit(":", 1) for p in os.environ["PHASEN"].split(",")]
opts = [] if os.environ["NEU"] == "true" else [
    {"id": o["id"], "name": o["name"], "color": o["color"], "description": o.get("description") or ""} for o in vorhanden]
namen = {o["name"] for o in opts}
fehlend = [{"name": n, "color": c, "description": ""} for n, c in phasen if n not in namen]
if not fehlend and os.environ["NEU"] != "true":
    print("")
else:
    def opt(o):
        teile = ([f'id: {json.dumps(o["id"])}'] if "id" in o else []) + [
            f'name: {json.dumps(o["name"])}', f'color: {o["color"]}', f'description: {json.dumps(o["description"])}']
        return "{" + ", ".join(teile) + "}"
    print('mutation { updateProjectV2Field(input: {fieldId: %s, singleSelectOptions: [%s]}) { clientMutationId } }'
          % (json.dumps(os.environ["STATUS_ID"]), ", ".join(opt(o) for o in opts + fehlend)))
PY
)"
if [ -n "$MUTATION" ]; then
  gh api graphql -f query="$MUTATION" >/dev/null
  echo "gesetzt: Phasen im Feld Status"
else
  echo "vorhanden: Phasen im Feld Status"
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
feld Typ "$TYPEN"
feld Bereich "$BEREICHE"
feld Aufwand "$AUFWAENDE"

if gh project link "$NUM" --owner "$OWNER" --repo "$REPO" >/dev/null 2>&1; then
  echo "verknüpft: $REPO"
else
  echo "Verknüpfung nicht gesetzt (schon verknüpft oder fehlende Rechte): gh project link $NUM --owner $OWNER --repo $REPO" >&2
fi

echo "Fertig. Im Browser: Board-Ansicht nach \"Status\" gruppieren (Standard)."
