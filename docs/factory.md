# Shopify Factory im Ablauf

Die Shopify Factory arbeitet freigegebene GitHub-Issues **unbeaufsichtigt** ab: Sie prüft das Issue, baut die Änderung, testet sie in einem unveröffentlichten Theme bzw. im Dev-Store und lässt das Ergebnis von einem zweiten, unabhängigen Agenten abnehmen. Am Ende steht ein Pull Request mit Belegen. **Review und Merge macht immer der Mensch.**

Der Dienst selbst (Runner, Docker-Image, Server-Einrichtung) liegt im Repo [`km-shopify-factory`](https://github.com/Kevin-Metzdorf/km-shopify-factory). Dieses Playbook beschreibt, wie die Factory in den SDD-Ablauf passt, und liefert die beiden Skills dafür.

## Wann Factory, wann selbst bauen?

| Factory | Selbst (mit `km-theme-feature`, `km-app-feature`, `km-bugfix`) |
|---------|---------------------------------------------------------------|
| Kriterien sind vollständig, einzeln prüfbar und freigegeben | Kriterien entstehen noch im Gespräch |
| Abgegrenztes Feature oder Bug, ein PR reicht | Querschnitt, Umbau, Design-Abgleich mit viel Abstimmung |
| Repo ist eingerichtet (`factory-setup`) | Repo noch nicht eingerichtet oder Spezial-Setup |

## Einmal je Repo: `factory-setup`

Der Skill prüft `AGENTS.md`, legt `.factory/setup.json` mit den Pflicht-Checks an (nur Checks, die es im Repo wirklich gibt), bindet die CI ein, synchronisiert die Labels (`./scripts/sync-labels.sh`), legt das Board an (`./scripts/setup-project.sh`) und nennt die Schritte auf dem Server (Repo zuordnen, Secrets nur für den Dev-Store).

## Je Issue: `to-factory`

Voraussetzungen, sonst keine Übergabe:
- Issue mit nummerierten Akzeptanzkriterien (`AK-x`, Gegeben/Wenn/Dann), einzeln mit Ja/Nein prüfbar.
- Keine Labels `needs-spec` oder `needs-approval`; bei Kundenarbeit ist die Freigabe im Epic dokumentiert.
- Optional: Zeile `Spec: docs/specs/<thema>.md` im Issue; die Datei liegt auf `main`.

Der Skill setzt das Label `factory`. Danach zeigt das Label `factory:<status>` und die Spalte im Board, wo das Issue steht.

## Status und Board

Die Factory nutzt das eingebaute Feld `Status` des Projects, das `setup-project.sh` mit den SDD-Phasen anlegt, und ergänzt nur ihre zusätzlichen Spalten.

| Label | Spalte | Bedeutung | Wer ist dran |
|-------|--------|-----------|--------------|
| `factory:new` | Neu | Übergeben, noch nicht geprüft | Factory |
| `factory:checking` | In Prüfung | Kriterien bzw. Bug-Beschreibung werden geprüft | Factory |
| `factory:question` | Rückfrage | Frage als Kommentar im Issue | **Mensch**: im Issue antworten |
| `factory:rejected` | Abgelehnt | So nicht baubar | **Mensch**: Kriterien überarbeiten (`km-change-request`, wenn die Spec betroffen ist) |
| `factory:approved` | Bereit | Geprüft, wartet auf einen freien Platz | Factory |
| `factory:working` | In Arbeit | Plan, Umsetzung, Tests (Feld `Schritt` zeigt den genauen Schritt) | Factory |
| `factory:accepting` | Abnahme | Unabhängiger Agent testet den PR | Factory |
| `factory:review` | Review | PR mit Checks, Screenshots, Annahmen ist bereit | **Mensch**: Review und Merge |
| `factory:done` | Done | Gemergt | – |
| `factory:failed` | Fehlgeschlagen | Technisch hängen geblieben | **Mensch**: Kommentar startet neuen Versuch |

Benachrichtigung in Slack (siehe `docs/werkzeuge.md`): `/github subscribe owner/repo +label:"factory:question"` in einem eigenen Kanal zeigt nur die Issues, die auf eine Antwort warten.

## Regeln

- Die Kriterien sind der Vertrag. Änderungen nur über den normalen Spec-Weg (`km-change-request`), nie nebenbei im laufenden Factory-Issue.
- Die Factory baut nur Code. Admin-Arbeit legt sie als `admin-task`-Issue an; die bleibt beim Menschen.
- Nie Live-Theme, kein `shopify app deploy`, keine Kundendaten: Diese Regeln stehen fest im Playbook des Runners.
- Review-Gate: Die unabhängige Abnahme der Factory plus das Review durch den Menschen im PR erfüllen das Review-Gate aus `docs/prozess.md`. Gemergt wird nur vom Menschen.
- Nach dem Merge geht es mit `km-release` weiter (Theme) – die Factory veröffentlicht nichts.
