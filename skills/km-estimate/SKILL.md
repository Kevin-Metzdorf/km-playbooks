---
name: km-estimate
description: Aufwand für eine eingeordnete Anfrage schätzen (Umsetzung, QA, Rollout, Admin-Arbeit) und dem Kunden in einfachen Worten als secret Gist erklären, was passiert, was es braucht und was freigegeben werden muss. Verwenden nach km-intake bei Features und Change Requests, bevor eine Spec oder Umsetzung beginnt. Nicht für Relaunch-Gesamtangebote (km-relaunch) und nicht für Preise oder Verträge.
license: MIT
compatibility: "git. Optional: gh CLI oder GitHub-MCP, Shopify Dev MCP."
---

# km-estimate – Aufwand schätzen und verständlich erklären

Ziel: Eine nachvollziehbare interne Schätzung im Issue und eine Kundenfassung, die ohne technisches Vorwissen verständlich ist. Preise entstehen außerhalb dieses Skills.

## Werkzeuge

- **GitHub (Issues):** über `gh` CLI oder ein GitHub-MCP. Ist keins verfügbar: Texte als Markdown ausgeben und die manuellen Schritte nennen.
- **Shopify-Prüfung:** über das Shopify Dev MCP, sonst Shopify-Skills oder shopify.dev. Ungeprüftes kennzeichnen.

## 1. Vorab

- `AGENTS.md` lesen; sie hat Vorrang. Anfrage-Issue (`km-intake`) und ggf. freigegebene Spec lesen.
- Betroffenen Code ansehen (Sections, Blocks, Snippets, App-Routen), statt aus der Beschreibung zu schätzen.

## 2. Zerlegen

Pro Teil eine Zeile, je mit Spanne in Stunden (min–max):

| Teil | Inhalt |
|------|--------|
| Umsetzung | Code-Änderungen je Datei-Gruppe, Schema/Editor-Settings |
| QA | Akzeptanzkriterien prüfen, Geräte/Breiten, Randfälle, Regression |
| Rollout | Preview, Abnahme, Live-Schaltung, kurzer Test danach |
| Admin-Arbeit | Metafelder, Navigation, App-Konfiguration – wer macht es (wir oder Kunde)? |
| Abstimmung | Rückfragen, Freigabe, Kundenfassungen |

- Annahmen und Risiken je Teil notieren; Risiken mit Auswirkung auf die Spanne.
- Unklarheiten, die die Spanne mehr als verdoppeln, sind Rückfragen, keine Annahmen.
- Bei App-Lösungen: laufende App-Kosten laut Anbieter (mit Datum) als eigenen Punkt nennen, nicht in Stunden umrechnen.

## 3. Interne Schätzung im Issue

Als Kommentar im Anfrage- oder CR-Issue: Tabelle, Summe als Spanne, Annahmen, Risiken, offene Fragen, Datum. Feld `Aufwand` im Project setzen (S ≤ 4 h · M ≤ 16 h · L > 16 h, Obergrenze der Spanne).

## 4. Kundenfassung (secret Gist)

Inhalt, in dieser Reihenfolge:
1. **Was wir von Ihnen brauchen** – Freigabe, Antworten, Material, mit Datum, falls es eilt.
2. **Was passiert** – das Ergebnis aus Sicht des Shop-Besuchers, in 2–4 Sätzen.
3. **Was dazugehört** – Umsetzung, Prüfung, Live-Schaltung, Arbeit im Shopify-Admin (wer macht was).
4. **Stand der Punkte** – jeder Punkt als entschieden · offen bei uns · ungeklärt.

Schreibregeln:
- Kurze Sätze, Alltagswörter; jeder unvermeidbare Fachbegriff wird in einem Halbsatz erklärt.
- Vor dem Schreiben die Primärquelle prüfen (Mail, Gesprächsnotiz, Freigabe), nicht nur die eigene Zusammenfassung.
- **Keine Stunden und keine Preise** im Gist; das Angebot geht getrennt (PDF/Mail).
- Nichts versprechen, was nicht geprüft ist. Eigene Planänderungen als Änderung mit Grund benennen.
- Keine Schuldzuweisung, keine Repo-Pfade, keine internen Notizen.

Veröffentlichen als secret Gist: `gh gist create --secret --desc "<Kunde/Projekt> – <Thema> · Stand <JJJJ-MM-TT>" <datei>`. Nie public. Gibt es ein Prüfskript für Kundenfassungen, dieses verwenden. Begleitnachricht von 2–3 Sätzen mit Link zum Kopieren in Teams, Mail oder Slack. Gist-Link und Stand im Issue eintragen.

## Feste Regeln

- Rückfragen an den Nutzer eine nach der anderen.
- Die Schätzung ist eine Spanne mit Annahmen, nie eine Zusage.
- Keine Zugangsdaten, Tokens oder personenbezogenen Daten.
- Nie selbst an den Kunden senden; Kevin verschickt.

## Ausgabe

1. Summe als Spanne und Größe S/M/L
2. Tabelle je Teil mit Annahmen und Risiken (intern)
3. Gist-Link und Begleitnachricht
4. Nächster Schritt (Spec, Umsetzungs-Issue oder Change Request)
