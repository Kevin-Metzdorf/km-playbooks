# Werkzeuge: GitHub, GitHub Projects, Slack

| Werkzeug | Rolle | Quelle der Wahrheit? |
|----------|-------|----------------------|
| GitHub Issues | Anfragen, Specs (Epic), Features, Bugs, Admin-Aufgaben, Change Requests, **Entscheidungen** | ja |
| GitHub Projects | Board: wo steht welches Issue, wie groß ist es | ja (Status) |
| GitHub PRs | Code, Review, Prüfnachweis | ja |
| Secret Gist | Kundenfassungen in einfacher Sprache | Kopie für den Kunden |
| Slack | eigene Notizen, Benachrichtigungen | **nein** |
| Teams, Mail, Slack | Eingang von Kundenanfragen, Versand der Gist-Links | nein |

Grundregel: **Was in Slack, Teams oder Mail entschieden wird, kommt nach GitHub** – als Kommentar im Issue oder als Entscheidungs-Issue (Formular „Entscheidung“, Label `decision`). Ein Chat-Verlauf ist nie der Beleg.

## GitHub Project einrichten

Einmal je Projekt-Repo:

```bash
gh auth refresh -s project                       # einmalig: Scope für Projects
./scripts/setup-project.sh owner/repo --dry-run  # zeigt, was angelegt würde
./scripts/setup-project.sh owner/repo            # legt an, was fehlt; mehrfach ausführbar
```

Ein Board je Repo (Entscheidung 2026-11-28). Das Skript legt das Project „`<repo>` – SDD“ an (anderer Titel mit `--titel`), verknüpft das Repo, setzt die Phasen als Spalten im eingebauten Feld `Status` und erstellt die Felder:

| Feld | Werte |
|------|-------|
| `Status` (eingebaut, Spalten) | Anfrage · Spec · Wartet auf Freigabe · Bereit · In Arbeit · Review · Kundenabnahme · Release · Done |
| `Typ` | Anfrage · Epic · Feature · Bug · Admin · CR · Entscheidung |
| `Bereich` | Theme · App · Admin |
| `Aufwand` | S (≤ 4 h) · M (≤ 16 h) · L (> 16 h), gesetzt von `km-estimate` |

Die Shopify Factory nutzt dasselbe Feld `Status`: Beim ersten Start ergänzt sie ihre zusätzlichen Spalten (Neu, In Prüfung, Rückfrage, Abgelehnt, Abnahme, Fehlgeschlagen). Bereit, In Arbeit und Review bedeuten in beiden dasselbe. **Done** setzt die Factory beim Merge; `km-release` setzt den Status danach auf Kundenabnahme und Release und am Ende wieder auf Done. **Abnahme** ist die Prüfung durch den Factory-Agenten vor dem Review; **Kundenabnahme** ist die Abnahme durch den Kunden im Preview nach dem Merge (`km-release`). Das Skript ordnet die Phasen in seiner Reihenfolge und stellt fremde Spalten vor `Done`; vorhandene Spalten behalten ihre ID, Werte der Issues bleiben erhalten. Bei einem neuen Project entfallen die Standardspalten Todo und In Progress. Details: [`docs/factory.md`](factory.md).

Labels kommen getrennt: `./scripts/sync-labels.sh owner/repo`.

## Slack

Slack ist privat: Notizblock und Meldekanal. Kunden-Kommunikation über Slack (falls ein Kunde dort schreibt) folgt denselben Regeln wie Teams und Mail: Anfrage → `km-intake` → Issue.

**Kanäle**
- `#notizen-<kunde>` je Kunde: Ideen, Zwischenstände, Gesprächsnotizen. Wird etwas daraus verbindlich, kommt es ins Issue; in Slack bleibt höchstens der Link.
- `#github-<kunde>` je Kunde (oder je Repo): Benachrichtigungen der GitHub-App.

**GitHub-App für Slack** (Syntax laut README von `integrations/slack`, Stand 2026-11):

```text
/github subscribe owner/repo
/github subscribe owner/repo reviews comments
/github subscribe owner/repo workflows:{event:"pull_request","push" branch:"main"}
/github unsubscribe owner/repo commits deployments
```

- Standardmäßig an: `issues`, `pulls`, `commits`, `releases`, `deployments`. Für Theme-Repos `commits` und `deployments` abbestellen, sonst wird es laut.
- Zuschalten: `reviews`, `comments`, `workflows` (CI-Läufe; ohne Filter nur Läufe zu PRs auf den Standard-Branch).
- Nur bestimmte Issues: `/github subscribe owner/repo +label:"factory:question"` – es gilt genau ein Label-Filter je Kanal; ein neuer ersetzt den alten.

**Nicht nach Slack:** Zugangsdaten, Tokens, personenbezogene Daten, Preise. Was nicht in ein Issue dürfte, gehört auch nicht in Slack.

## Entscheidungen

Jede Entscheidung, auf die sich Arbeit stützt (Kunde, Kevin oder gemeinsam), ist ein Issue mit Formular „Entscheidung“: Frage, Entscheidung, Begründung, wer, wann, Beleg. Danach schließen. PRs und Specs nennen die Nummer (`Entscheidung #57`). Eine geänderte Entscheidung ist ein neues Issue, das auf das alte verweist.
