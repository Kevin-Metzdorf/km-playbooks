---
name: km-release
description: Gemergte Theme- oder App-Änderung sicher live bringen – Abnahme durch den Kunden im Preview (einfache Abnahme-Liste als secret Gist), Live-Schaltung als admin-task, kurzer Test nach der Live-Schaltung und Rückweg. Verwenden, wenn ein Feature oder Fix gemergt ist und in den Live-Shop soll. Nicht für Relaunch-Go-Lives (km-relaunch) und nicht für das Review (km-pr-review).
license: MIT
compatibility: "git, Shopify CLI. Optional: gh CLI oder GitHub-MCP, Browser."
---

# km-release – Vom Merge in den Live-Shop

Ziel: Der Kunde nimmt im Preview ab, die Live-Schaltung ist dokumentiert und umkehrbar, und nach der Live-Schaltung ist geprüft, dass nichts kaputt ist. Der Agent veröffentlicht **nie** selbst.

## Werkzeuge

- **GitHub (Issues, PRs):** über `gh` CLI oder ein GitHub-MCP. Ist keins verfügbar: Texte als Markdown ausgeben und die manuellen Schritte nennen.
- **Shopify:** Shopify CLI nur für unveröffentlichte Themes (`shopify theme push --unpublished` bzw. die Dev-Umgebung aus `AGENTS.md`), `shopify theme list` zum Prüfen der Rollen.

## 1. Vorab

- `AGENTS.md` lesen; sie hat Vorrang (Theme-IDs, Umgebungen, Freigaberegeln).
- PR gemergt, Review dokumentiert, CI grün. Sonst stoppen.
- `shopify theme list`: welches Theme ist live, welches ist das Preview? Rollen nie aus der Doku übernehmen, sondern prüfen.

## 2. Preview bereitstellen

- Stand von `main` in ein unveröffentlichtes Theme bzw. die Dev-Umgebung bringen.
- Preview-Link und Theme-Editor-Link notieren.

## 3. Abnahme durch den Kunden (secret Gist)

- Abnahme-Liste aus den Akzeptanzkriterien, als „Wenn Sie … tun, dann sehen Sie …“, je mit Link zur Seite und Kästchen.
- Oben: „Was wir von Ihnen brauchen“ – prüfen und mit „Abgenommen“ oder einer Rückmeldung antworten, ggf. bis Datum.
- Schreibregeln: kurze Sätze, Alltagswörter, Fachbegriffe in einem Halbsatz erklären, keine Repo-Pfade, keine Preise, nichts Ungeprüftes versprechen.
- Veröffentlichen als secret Gist (`gh gist create --secret`, nie public; ein vorhandenes Prüfskript für Kundenfassungen verwenden), Begleitnachricht mit Link zum Kopieren in Teams, Mail oder Slack.
- Abnahme-Nachweis (wer, wann, Beleg) im Issue eintragen. Rückmeldung mit Fehler → `km-bugfix`; neuer Wunsch → `km-change-request`.

## 4. Live-Schaltung als `admin-task`

Issue (Label `admin-task`) mit:
- Was live geht (PRs, Version/Commit), betroffene Templates und Einstellungen.
- Wer schaltet (Kunde oder Kevin nach schriftlicher Freigabe), wann.
- Vorher: Sicherung des Live-Themes (Duplikat im Admin, Name mit Datum) bzw. bei Apps die vorherige Version.
- Admin-Arbeit, die gleichzeitig nötig ist (Metafelder, Navigation, App-Einstellungen).

## 5. Kurzer Test nach der Live-Schaltung

Innerhalb einer Stunde, im Live-Shop, ohne Bestellung abzuschicken:
- Startseite, eine Kollektion, eine betroffene Produktseite, Warenkorb, Weg zur Kasse.
- Jedes Akzeptanzkriterium der Änderung einmal, Handy und Desktop.
- Browser-Konsole ohne neue Fehler.
Ergebnis als Kommentar im `admin-task`-Issue.

## 6. Rückweg

- Im Issue festhalten: welches Theme bzw. welche Version zurückgeht und wer das tut.
- Bei Fehlern im Live-Shop: erst zurück auf die Sicherung, dann `km-bugfix`. Nicht im Live-Theme reparieren.

## Feste Regeln

- Nie `shopify theme publish`, nie `--live`, nie `--allow-live` durch den Agenten.
- `config/settings_data.json` nur nach den Regeln der `AGENTS.md`.
- Keine Testbestellungen im Live-Shop ohne Absprache; keine personenbezogenen Daten in Issues.
- Nie selbst an den Kunden senden; Kevin verschickt.

## Ausgabe

1. Preview-Link und Gist-Link mit Begleitnachricht
2. Link zum `admin-task`-Issue der Live-Schaltung
3. Ergebnis des Tests nach der Live-Schaltung
4. Rückweg in einem Satz
