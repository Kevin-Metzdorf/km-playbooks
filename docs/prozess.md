# SDD-Prozess

```
Anfrage → Spezifikation → Klärung & Freigabe → Plan → Implementierung → Prüfung → Release
   ▲                                                                                │
   └──────────── neue Erkenntnis = Spec anpassen, nicht Code raten ─────────────────┘
```

Kunden schreiben über Teams, Mail oder Slack. Jede Anfrage wird ein Issue; alles, was der Kunde lesen soll, geht als secret Gist in einfacher Sprache raus. Werkzeuge und ihre Rollen: [`docs/werkzeuge.md`](werkzeuge.md).

Jede Phase endet mit einem **Artefakt** und einem **Gate**. Erst wenn das Gate erfüllt ist, geht es weiter.

Der Ablauf hängt nicht an einem Werkzeug. Welche Coding-Agenten unterstützt sind und was je Agent zu beachten ist: [`docs/agenten.md`](agenten.md).

## Phasen

| # | Phase | Frage | Artefakt | Gate | Skill |
|---|-------|-------|----------|------|-------|
| 0 | Anfrage | Was will der Kunde, was ist es? | Anfrage-Issue, Rückfragen als Gist, interne Schätzung, Kundenfassung der Schätzung | Eingeordnet (Bug · Feature · CR · Beratung · Admin); bei Feature und CR Schätzung vom Kunden freigegeben | `km-intake`, `km-estimate` |
| 1 | Anforderung | Warum, was grob? | Epic-Issue | Ziel, Nicht-Ziele, Erfolgsmessung schriftlich | `km-sdd-spec` |
| 2 | Spezifikation | Was genau? | `docs/specs/<thema>.md` + Feature-Issues | Jedes Kriterium mit Ja/Nein prüfbar | `km-sdd-spec` |
| 3 | Klärung & Freigabe | Eindeutig und abgenommen? | Spec v1.0 + Epic-Issue mit vollständigem Spec-Text + Kundenfassung als secret Gist + Freigabe-Nachweis | Dokumentierte Freigabe im Epic (wer, wann, Version, Beleg: Gist-URL + Stand, Mail-Datum oder Link) | `km-sdd-spec` |
| 4 | Plan | Wie, in welcher Reihenfolge? | Umsetzungsplan, vorgelegt vor jeder Dateiänderung | Jeder Schritt ↔ ein Kriterium | Situations-Skill |
| 5 | Implementierung | Bauen | Branch + PR je Issue | CI/Theme Check grün, PR verlinkt Issue | Situations-Skill |
| 5a | Implementierung durch die Factory | Unbeaufsichtigt bauen | PR mit Belegen und unabhängiger Abnahme | Label `factory:review` | `to-factory` ([`docs/factory.md`](factory.md)) |
| 6 | Prüfung | Erfüllt es die Spec? | Review durch Kevin oder einen Agenten in frischem Kontext im PR | Alle Kriterien ✅, Review-Ergebnis mit Datum im PR, Merge durch Kevin | `km-pr-review` |
| 7 | Release | Sicher live? | Preview (Duplikat des Live-Themes), Abnahme-Gist, `admin-task` Veröffentlichung, Test danach | Abnahme belegt, Test nach Veröffentlichung im Issue | `km-release` |

Für Theme-Repos gehören der grüne Theme-Check-Pflicht-Check und – wenn in der
Spec Performance-Ziele stehen – der Lighthouse-Lauf zur Prüfung. Einrichtung,
Secrets und Branch-Regel: [`docs/ci.md`](ci.md).

## Wann voll, wann schlank?

| Aufgabe | Vorgehen | Skill |
|---------|----------|-------|
| Relaunch, neue App, Checkout-/Admin-Extension | Voller Prozess, Spec-Dokument, alle Gates | `km-relaunch`, `km-app-feature` |
| Einzel-Feature aus einer Kundenanfrage („wie auf Shop X“) | Anfrage → Schätzung → Freigabe → Feature-Issue mit nummerierten Kriterien und Freigabe-Nachweis (`km-estimate` Abschnitt 5) → Umsetzung (selbst oder Factory) → Review → Release | `km-intake`, `km-estimate`, `km-theme-feature` oder `to-factory`, `km-pr-review`, `km-release` |
| Neue Section / neues Feature | Feature-Issue mit Kriterien + kurzer Plan | `km-theme-feature`, `km-app-feature` |
| Bug / kleine Änderung | Bug-Issue mit 1–3 Kriterien, direkt umsetzen | `km-bugfix` |
| Wunsch gegen freigegebene Spec | Change Request | `km-change-request` |
| Fremdes Repo übernehmen | Belegter Scan vor der ersten Änderung | `km-project-scan` |
| Barrierefreiheit grob prüfen | Zeitboxiertes Audit | `km-a11y-audit` |

## GitHub Project

Anlegen mit `./scripts/setup-project.sh owner/repo` ([`docs/werkzeuge.md`](werkzeuge.md)).

**Status-Spalten:** `Anfrage` → `Spec` → `Wartet auf Freigabe` → `Bereit` → `In Arbeit` → `Review` → `Kundenabnahme` → `Release` → `Done`. Die Shopify Factory ergänzt im selben Feld ihre Spalten (`Neu`, `In Prüfung`, `Rückfrage`, `Abgelehnt`, `Abnahme` – Prüfung durch den Factory-Agenten vor dem Review –, `Fehlgeschlagen`).

Felder: `Typ` (Anfrage/Epic/Feature/Bug/Admin/CR/Entscheidung), `Bereich` (Theme/App/Admin), `Aufwand` (S/M/L, aus `km-estimate`).

## Labels

Siehe `labels.yml`. Kern: `anfrage`, `epic`, `feature`, `bug`, `admin-task`, `change-request`, `decision`, `question`, `needs-spec`, `needs-approval`. Factory: `factory` und `factory:<status>` ([`docs/factory.md`](factory.md)).

## Entscheidungen

Jede Entscheidung, auf die sich Arbeit stützt, ist ein Issue mit Formular „Entscheidung“ (Label `decision`): Frage, Entscheidung, Begründung, wer, wann, Beleg. Specs und PRs nennen die Nummer. Was in Teams, Mail oder Slack entschieden wird, kommt so nach GitHub; der Chat ist nie der Beleg.

## Code vs. Shopify Admin

Alles, was im Shopify Admin passiert, ist **kein Code** und bekommt ein eigenes Issue mit Label `admin-task`:
Metafield-/Metaobject-Definitionen und Inhalte, Navigation, Redirects, Markets, Domains, Checkout-Einstellungen, App-Installation und -Konfiguration, Theme veröffentlichen.

## Feste Regeln

- `AGENTS.md` im Projekt-Repo ist die Quelle der Wahrheit für Stack, Konventionen und Definition of Done.
- `config/settings_data.json` wird nie angefasst.
- Nie auf ein Live-Theme pushen und nie veröffentlichen; Release über ein Duplikat des Live-Themes, das der Kunde (oder Kevin nach schriftlicher Freigabe) veröffentlicht, nie der Agent (`km-release`).
- Shopify-API- und Liquid-Verhalten über das Shopify Dev MCP prüfen (sonst Shopify-Skills oder shopify.dev; Ungeprüftes kennzeichnen); API-Version nennen.
- Keine Zugangsdaten, Tokens oder personenbezogenen Daten in Issues, Logs oder Commits.
- Kundenfassungen nur als secret Gist (nie public) und ohne interne Abschnitte (API-Versionen, Repo-Pfade, Aufwände); Gist-Link und Stand im Epic.

## Kunde und Freigabe

GitHub Issues sind der sichtbare Ablauf: Das Epic-Issue trägt den vollständigen Spec-Text und den Freigabe-Nachweis. Die Spec entsteht im Repo. Der Standardweg zum Kunden ist ein secret Gist-Link (Kundenfassung in einfacher Sprache), verschickt über den Kanal des Kunden (Teams, Mail oder Slack); derselbe Kanal ist Rückweg für Fragen und Freigaben. Eine Freigabe wird mit Wortlaut, Datum und Absender-Rolle ins Issue übernommen. Confluence ist optional und wird nur genutzt, wenn der Kunde es nutzt. Details: [`docs/kunde.md`](kunde.md).

## Wo steht was

| Ort | Inhalt | Rolle |
|-----|--------|-------|
| GitHub Issues | Anfrage-Issues, Epic-Issue mit vollständigem Spec-Text und Freigabe-Nachweis, Feature-, Admin- und Entscheidungs-Issues, PRs | sichtbarer Ablauf |
| `docs/specs/<thema>.md` | versionierte Spec | Quelle der Wahrheit |
| GitHub Gist (secret, Standard) | Kundenfassung der Spec, Audits, offene Punkte, Status | Kundenkanal |
| Teams, Mail, Slack (Kanal des Kunden) | Anfragen, Freigaben, Rückfragen, Versand des Gist-Links | Rückkanal, nie Beleg ohne Übernahme ins Issue |
| GitHub Project | Spalten und Felder je Issue | Arbeitsstand |
| Slack (privat) | eigene Notizen, GitHub-Benachrichtigungen | Notizblock |
| Confluence (optional) | Kundenfassung, Freigaben, wenn der Kunde Confluence nutzt | optionaler Kanal |

Die Spec-Datei bleibt die Quelle, das Epic-Issue ist die sichtbare Kopie mit derselben Version, der Gist die Kundenfassung. Bei Versionsänderungen werden Epic-Text und Gist aktualisiert, es gibt keine zwei Quellen.

## Change Requests

Alles, was nicht in der freigegebenen Spec steht, ist ein Change Request (Issue-Formular „Change Request“): Auswirkung auf Aufwand und Termin bewerten, Kunde gibt frei, dann Spec aktualisieren.
