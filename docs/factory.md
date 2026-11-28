# Shopify Factory im Ablauf

Die Shopify Factory arbeitet freigegebene GitHub-Issues **unbeaufsichtigt** ab: Sie prüft das Issue, baut die Änderung, testet sie in einem unveröffentlichten Theme bzw. im Dev-Store und lässt das Ergebnis von einem zweiten, unabhängigen Agenten abnehmen. Am Ende steht ein Pull Request mit Belegen. **Gemergt wird immer vom Menschen.**

Der Dienst selbst (Runner, Docker-Image, Server-Einrichtung) liegt im privaten Repo `km-shopify-factory`. Dieses Playbook beschreibt, wie die Factory in den SDD-Ablauf passt, und liefert die beiden Skills dafür.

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
- Keine Labels `needs-spec` oder `needs-approval`; bei Kundenarbeit ist die Freigabe im Epic bzw. beim Einzel-Feature im Feature-Issue dokumentiert.
- Optional: Zeile `Spec: docs/specs/<thema>.md` im Issue; die Datei liegt auf `main`.

Der Skill setzt das Label `factory`. Danach zeigt das Label `factory:<status>` und die Spalte im Board, wo das Issue steht.

## Status und Board

Die Factory nutzt das eingebaute Feld `Status` des Projects, das `setup-project.sh` mit den SDD-Phasen anlegt, und ergänzt nur ihre zusätzlichen Spalten. Gilt: ein Board je Repo (Entscheidung 2026-11-28). Der Runner kennt derzeit nur ein Board in seiner Config; Board je Repo ist im Factory-Repo als Issue offen. Bis dahin landen Factory-Karten nur auf dem dort eingetragenen Board.

| Label | Spalte | Bedeutung | Wer ist dran |
|-------|--------|-----------|--------------|
| `factory:new` | Neu | Übergeben, noch nicht geprüft | Factory |
| `factory:checking` | In Prüfung | Kriterien bzw. Bug-Beschreibung werden geprüft | Factory |
| `factory:question` | Rückfrage | Frage als Kommentar im Issue | **Mensch**: im Issue antworten |
| `factory:rejected` | Abgelehnt | So nicht baubar | **Mensch**: Kriterien überarbeiten (`km-change-request`, wenn die Spec betroffen ist), danach im Issue kommentieren – erst der Kommentar startet die neue Prüfung |
| `factory:approved` | Bereit | Geprüft, wartet auf einen freien Platz | Factory |
| `factory:working` | In Arbeit | Architektur, Umsetzung, Tests (Feld `Schritt` zeigt den genauen Schritt) | Factory |
| `factory:accepting` | Abnahme | Unabhängiger Agent testet den PR | Factory |
| `factory:review` | Review | PR mit Checks, Screenshots, Annahmen ist bereit | **Mensch**: Review und Merge. Review-Anmerkungen in den PR schreiben: Ein Kommentar im Issue gilt als Änderungswunsch und startet einen neuen Bau |
| `factory:done` | Done | Gemergt | **Mensch**: mit `km-release` weiter; dabei Status auf Kundenabnahme, Release und am Ende wieder Done setzen |
| `factory:failed` | Fehlgeschlagen | Technisch hängen geblieben | **Mensch**: Kommentar startet neuen Versuch |

Benachrichtigung in Slack (siehe `docs/werkzeuge.md`): `/github subscribe owner/repo +label:"factory:question"` in einem eigenen Kanal zeigt nur die Issues, die auf eine Antwort warten.

## Regeln

- Die Kriterien sind der Vertrag. Änderungen nur über den normalen Spec-Weg (`km-change-request`), nie nebenbei im laufenden Factory-Issue.
- Die Factory baut nur Code. Admin-Arbeit legt sie als `admin-task`-Issue an; die bleibt beim Menschen.
- Nie Live-Theme, `shopify app deploy` nur nach ausdrücklicher Freigabe im Issue, keine Kundendaten: Diese Regeln stehen fest im Playbook des Runners.
- Als Antwort zählt nur ein Kommentar von Nutzern, die in der Factory-Config als `allowedUsers` stehen.
- Review-Gate wie in `docs/prozess.md`: Review durch Kevin oder einen Agenten in frischem Kontext (`km-pr-review`), zusätzlich zur Abnahme der Factory. Gemergt wird nur vom Menschen.
- Nach dem Merge geht es mit `km-release` weiter (Theme) – die Factory veröffentlicht nichts.
