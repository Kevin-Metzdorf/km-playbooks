---
name: km-release
description: Gemergte Theme-Änderung sicher live bringen – Preview als frisches Duplikat des Live-Themes, Abnahme durch den Kunden (einfache Abnahme-Liste als secret Gist), Veröffentlichung durch den Kunden als admin-task, kurzer Test danach und Rückweg. Verwenden, wenn ein Theme-Feature oder -Fix gemergt ist und in den Live-Shop soll. Nicht für Apps (eigener Ablauf), nicht für Relaunch-Go-Lives (km-relaunch) und nicht für das Review (km-pr-review).
license: MIT
compatibility: "git, Shopify CLI. Optional: gh CLI oder GitHub-MCP, Browser."
---

# km-release – Vom Merge in den Live-Shop (Theme)

Ziel: Der Kunde nimmt im Preview ab und veröffentlicht genau dieses Preview. Dabei geht keine Änderung verloren, die der Kunde selbst im Live-Theme gemacht hat, und das alte Live-Theme bleibt als Rückweg erhalten. Der Agent veröffentlicht **nie** selbst und pusht **nie** auf das Live-Theme.

## Werkzeuge

- **GitHub (Issues, PRs):** über `gh` CLI oder ein GitHub-MCP. Ist keins verfügbar: Texte als Markdown ausgeben und die manuellen Schritte nennen.
- **Shopify CLI:** `shopify theme list`, `shopify theme duplicate`, `shopify theme pull`, `shopify theme push` – nur gegen das Duplikat. Flags vor der Nutzung in der Shopify-Doku prüfen (Shopify Dev MCP oder shopify.dev), nicht aus dem Gedächtnis.

## 1. Vorab

- `AGENTS.md` lesen; sie hat Vorrang (Umgebungen, Theme-IDs, Freigaberegeln, was mit `config/settings_data.json` und Template-JSONs gilt).
- PR gemergt, Review dokumentiert, CI grün. Sonst stoppen.
- `shopify theme list`: ID und Name des Live-Themes notieren. Rollen nie aus der Doku übernehmen, sondern prüfen.

## 2. Preview = Duplikat des Live-Themes

- Das Live-Theme duplizieren (`shopify theme duplicate` oder im Admin), Name mit Datum, z. B. „Release <JJJJ-MM-TT> <Thema>“. Damit enthält das Preview alle aktuellen Inhalte und Einstellungen des Kunden.
- Auf das Duplikat **nur den Code** aus `main` pushen: `shopify theme push --theme <Duplikat-ID> --nodelete` und dabei kundengepflegte Dateien auslassen (`--ignore` für `config/settings_data.json`, `templates/*.json`, `sections/*.json`), soweit die `AGENTS.md` nichts anderes festlegt.
- Ändert die Umsetzung eine dieser JSON-Dateien bewusst: Datei vorher aus dem Duplikat pullen, Unterschied zu `main` prüfen, nur die beabsichtigte Änderung übernehmen und im Issue festhalten.
- Vor jedem Push prüfen, dass `<Duplikat-ID>` nicht die Live-ID ist.
- Preview-Link und Theme-Editor-Link notieren. Hinweis „ungeprüft“, falls der Shop passwortgeschützt ist (Preview-Zugang für den Kunden vorher testen).

## 3. Abnahme durch den Kunden (secret Gist)

- Abnahme-Liste aus den Akzeptanzkriterien, **ohne AK-IDs**, als nummerierte Liste „Wenn Sie … tun, dann sehen Sie …“, je mit Link zur Seite.
- Antwortweg: „Abgenommen“ oder Nummer + was nicht stimmt.

Schreibregeln:
- Oben „Was wir von Ihnen brauchen“, nummeriert; darunter, worum es geht, und der Stand jedes Punkts (entschieden · offen bei uns · ungeklärt).
- Kurze Sätze, Alltagswörter; jeder unvermeidbare Fachbegriff wird in einem Halbsatz erklärt; Fragen möglichst als Ja/Nein oder Auswahl.
- Vorher die Primärquelle prüfen (Mail, Gesprächsnotiz, Freigabe), nicht nur die eigene Zusammenfassung.
- Entschiedenes nicht neu öffnen; eigene Planänderungen als Änderung mit Grund benennen; keine Schuldzuweisung.
- Nichts versprechen, was nicht geprüft ist.
- Nicht hinein: Stunden, Preise, Repo-Pfade, AK-IDs, interne Notizen, personenbezogene Daten, Daten anderer Kunden.

Veröffentlichen mit dem Skript `publish-kundenfassung.sh` des Playbooks (`--kunde --thema --version --datei`; prüft interne Marker und legt einen secret Gist an). Ohne Skript: `gh gist create --secret --desc "<Kunde/Projekt> – <Thema> · Stand <JJJJ-MM-TT> · v<Version>" <datei>`. Nie public. Dazu eine Begleitnachricht von 2–3 Sätzen mit dem Link, die der Nutzer über den Kanal des Kunden (Teams, Mail, Slack) verschickt.

- Status im Project auf „Kundenabnahme“ setzen (falls vorhanden), sobald die Abnahme-Liste verschickt ist.
- Abnahme-Nachweis im Feature-Issue eintragen: wer, wann, Wortlaut bzw. Beleg. Kommt die Abnahme über Teams oder Slack, Wortlaut, Datum und Absender-Rolle ins Issue übernehmen; dann ist das Issue der Beleg.
- Rückmeldung mit Fehler → `km-bugfix`; neuer Wunsch → `km-change-request`.

## 4. Veröffentlichung als `admin-task`

Status des Feature-Issues auf „Release“ setzen (falls vorhanden). Issue (Label `admin-task`) mit:
- Welches Theme veröffentlicht wird (Name und ID des Duplikats), welche PRs bzw. welcher Commit darin steckt.
- Wer veröffentlicht (Kunde, oder der Nutzer nach schriftlicher Freigabe) und wann.
- Rückweg: das bisherige Live-Theme (Name, ID) bleibt unverändert in der Theme-Bibliothek.
- Hinweis: Änderungen, die der Kunde zwischen Duplikat und Veröffentlichung noch im alten Live-Theme macht, sind im neuen Theme nicht enthalten. Bis zur Veröffentlichung dort nichts mehr ändern oder kurz vorher neu duplizieren.
- Admin-Arbeit, die gleichzeitig nötig ist (Metafelder, Navigation, App-Einstellungen).

## 5. Kurzer Test nach der Veröffentlichung

Innerhalb einer Stunde, im Live-Shop, ohne Bestellung abzuschicken:
- Startseite, eine Kollektion, eine betroffene Produktseite, Warenkorb, Weg zur Kasse.
- Jedes Akzeptanzkriterium der Änderung einmal, Handy und Desktop.
- Browser-Konsole ohne neue Fehler.
Ergebnis als Kommentar im `admin-task`-Issue. Danach Status des Feature-Issues auf „Done“.

## 6. Rückweg

- Bei Fehlern im Live-Shop: das bisherige Live-Theme wieder veröffentlichen (Kunde bzw. Nutzer im Admin), dann `km-bugfix`. Nicht im Live-Theme reparieren.

## Feste Regeln

- Nie veröffentlichen: kein `shopify theme publish`, kein `shopify theme push --publish`.
- Nie auf das Live-Theme pushen: kein `--live`, kein `--allow-live`, kein `--theme` mit der Live-ID.
- Kundengepflegte JSON-Dateien nur nach Abschnitt 2 und den Regeln der `AGENTS.md`.
- Keine Testbestellungen im Live-Shop ohne Absprache; keine personenbezogenen Daten in Issues.
- Nie selbst an den Kunden senden; der Nutzer verschickt.

## Ausgabe

1. Preview-Link (Duplikat) und Gist-Link mit Begleitnachricht
2. Link zum `admin-task`-Issue der Veröffentlichung
3. Ergebnis des Tests nach der Veröffentlichung
4. Rückweg in einem Satz
