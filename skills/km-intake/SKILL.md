---
name: km-intake
description: Kundenanfrage aus Teams, Mail oder Slack aufnehmen, verstehen und einordnen (Bug, Feature, Change Request, Beratung) – inklusive Analyse eines Vorbild-Shops („Funktion wie auf Shop X“), Rückfragen als einfache Kundenfassung (secret Gist) und Anfrage-Issue. Verwenden, wenn eine neue Kundennachricht eingeht und noch kein Issue existiert. Nicht für die Spec selbst (km-sdd-spec), nicht für die Aufwandsschätzung (km-estimate).
license: MIT
compatibility: "git. Optional: gh CLI oder GitHub-MCP, Browser für den Vorbild-Shop, Shopify Dev MCP."
---

# km-intake – Anfrage aufnehmen und einordnen

Ziel: Aus einer losen Nachricht wird ein Issue, das jeder versteht, und eine Rückfragen-Liste, die der Kunde ohne Fachwissen beantworten kann. In diesem Skill wird **kein Code** geschrieben und **nichts geschätzt**.

## Werkzeuge

- **GitHub (Issues):** über `gh` CLI oder ein GitHub-MCP. Ist keins verfügbar: Issue-Text als Markdown ausgeben und die manuellen Schritte nennen.
- **Vorbild-Shop:** im Browser ansehen; Quelltext und Netzwerkanfragen prüfen. Ohne Browser: als „ungeprüft“ kennzeichnen.
- **Shopify-Prüfung:** über das Shopify Dev MCP, sonst Shopify-Skills oder shopify.dev. Nie aus dem Gedächtnis.

## 1. Vorab

- `AGENTS.md` des Repos lesen; sie hat Vorrang.
- Offene Issues, freigegebene Specs (`docs/specs/`) und Entscheidungen (Label `decision`) prüfen. Ist das Anliegen schon entschieden oder in einer freigegebenen Spec, das sagen und auf diese Stelle verweisen, statt es neu zu öffnen.

## 2. Anfrage festhalten

- Quelle (Teams · Mail · Slack · Gespräch), Datum, Absender-Rolle (keine privaten Kontaktdaten), Wortlaut sinngemäß in 2–4 Sätzen.
- Was der Kunde erreichen will (Ziel), nicht nur, was er beschreibt (Lösung).

## 3. Vorbild-Shop analysieren (nur bei „wie auf Shop X“)

- Beobachtetes Verhalten Schritt für Schritt: Seite, Auslöser, Ergebnis; Desktop und Mobil.
- **Theme-Code oder App?** Belege suchen: App-Blöcke und Skripte im Quelltext (`/apps/`, Script-Domains von App-Anbietern), Netzwerkanfragen, Shopify-Funktionen (Bundles, Filter, Märkte). Ergebnis mit Beleg oder „ungeprüft“.
- Bei App: Name, Kostenmodell laut Anbieterseite (Datum nennen), Abhängigkeit vom Shopify-Plan.
- Unterschiede zum Kundenshop: Theme, Plan, Märkte, Sprachen, Produktdaten.

## 4. Einordnen

| Fall | Erkennungszeichen | Nächster Skill |
|------|-------------------|----------------|
| Bug | Etwas funktioniert nicht wie spezifiziert oder früher | `km-bugfix` |
| Change Request | Es gibt eine freigegebene Spec, der Wunsch steht nicht darin | `km-change-request` |
| Feature | Neues ohne freigegebene Spec | `km-estimate`, danach `km-sdd-spec` bzw. `km-theme-feature` / `km-app-feature` |
| Beratung | Frage ohne Umsetzungswunsch | Antwort als Kundenfassung, kein Umsetzungs-Issue |
| Admin | Lösung liegt im Shopify Admin, nicht im Code | `admin-task`-Issue |

## 5. Rückfragen

- Nur Fragen, die Umfang, Verhalten oder Freigabe ändern; Kleinigkeiten als Annahme notieren.
- Typische Lücken: gilt es für alle Produkte oder nur einige, für eingeloggte Kunden, bei Rabatten, in allen Märkten und Sprachen, auf dem Handy, was passiert bei „leer“ oder „ausverkauft“.
- Möglichst als Ja/Nein- oder Auswahlfrage, mit Beispiel.

## 6. Kundenfassung (secret Gist)

Schreibregeln:
- Oben „Was wir von Ihnen brauchen“, nummeriert; darunter, worum es geht, und der Stand jedes Punkts (entschieden · offen bei uns · ungeklärt).
- Kurze Sätze, Alltagswörter; jeder unvermeidbare Fachbegriff wird in einem Halbsatz erklärt; Fragen möglichst als Ja/Nein oder Auswahl.
- Vorher die Primärquelle prüfen (Mail, Gesprächsnotiz, Freigabe), nicht nur die eigene Zusammenfassung.
- Entschiedenes nicht neu öffnen; eigene Planänderungen als Änderung mit Grund benennen; keine Schuldzuweisung.
- Nichts versprechen, was nicht geprüft ist.
- Nicht hinein: Stunden, Preise, Repo-Pfade, AK-IDs, interne Notizen, personenbezogene Daten, Daten anderer Kunden.

Veröffentlichen mit dem Skript `publish-kundenfassung.sh` des Playbooks (`--kunde --thema --version --datei`; prüft interne Marker und legt einen secret Gist an). Ohne Skript: `gh gist create --secret --desc "<Kunde/Projekt> – <Thema> · Stand <JJJJ-MM-TT> · v<Version>" <datei>`. Nie public. Dazu eine Begleitnachricht von 2–3 Sätzen mit dem Link, die der Nutzer über den Kanal des Kunden (Teams, Mail, Slack) verschickt.

## 7. Issue anlegen

Formular „Anfrage“ (Label `anfrage`) mit Quelle, Datum, Absender-Rolle, Zusammenfassung, Ziel, Vorbild-Analyse, Einordnung, nächstem Skill, Gist-Link und Stand. Vor dem Anlegen den Text zeigen und bestätigen lassen.

## Feste Regeln

- Rückfragen an den Nutzer (nicht an den Kunden) eine nach der anderen.
- Entschiedenes und Freigegebenes nicht neu öffnen; auf die Stelle verweisen.
- Keine Zugangsdaten, Tokens oder personenbezogenen Daten in Issue, Gist oder Log.
- Nie selbst an den Kunden senden; der Nutzer verschickt.

## Ausgabe

1. Einordnung in einem Satz mit nächstem Skill
2. Vorbild-Analyse (falls zutreffend) mit Belegen bzw. „ungeprüft“
3. Gist-Link und Begleitnachricht
4. Link zum Anfrage-Issue
