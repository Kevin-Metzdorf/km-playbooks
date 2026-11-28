---
name: km-project-scan
description: Belegter Projekt-/Repo-Scan, der die tatsächlichen Randbedingungen eines Repos (Shopify-Theme, Shopify-App oder generisch) erhebt und die Agenten-Doku (AGENTS.md, ggf. Brücken- und Mirror-Dateien einzelner Agenten) ohne Annahmen in Zusammenarbeit mit dem Auftraggeber aktualisiert. Verwenden, wenn ein Agent das Projekt verlässlich verstehen soll, bevor er arbeitet, oder wenn Doku und Codebasis auseinanderlaufen. Nicht für PR-Reviews (km-pr-review), Feature-Umsetzung (km-theme-feature/km-app-feature) oder Accessibility-Audits (km-a11y-audit).
license: MIT
compatibility: "git, Python 3. Shopify-Repos: Shopify CLI (theme check). Optional: gh CLI (PR anlegen)."
---

# km-project-scan – Randbedingungen erheben, Doku ohne Annahmen nachziehen

## Worum es geht

Ein Agent, der ein fremdes Repo übernimmt, trifft sonst Annahmen: über den Stack, den Build, die
„richtige" CSS-Ablage, über Dateien, die man nicht anfassen darf. Der Scan ersetzt diese Annahmen
durch **Belege** und schreibt das Ergebnis in **eine** verbindliche Doku, die der Auftraggeber
freigegeben hat.

Der wertvollste Output ist nicht der Code-Überblick, sondern die **Konfliktmatrix**: dort, wo Doku
und Realität auseinanderlaufen, entstehen die teuersten Fehler. Ein Scan, der nur Dateien zählt,
ist wertlos.

## Grundsätze (gelten immer)

1. **Keine Aussage ohne Beleg.** Jede Regel bekommt `datei:zeile` oder eine Kommandoausgabe.
   Was sich nicht belegen lässt (Jira-Tools, Admin-Zustand, Live-Theme), wird als „nur extern
   prüfbar" markiert — nicht als Fakt geschrieben.
2. **Doku ist Teil des Scans.** Erst die Doku-Dateien inventarisieren, dann prüfen, welche Aussagen
   davon heute noch stimmen. Widersprüche zwischen Doku-Dateien sind ein eigener Befund.
3. **Nichts an der Doku ändern, was nicht vorher gefragt und beantwortet wurde.** Jede
   Glaubensfrage („welche CSS-Regel gilt?", „Brücken-Datei für Agent X ja/nein?") ist eine Frage mit Optionen und
   Empfehlung — kein stiller Default.
4. **Nur Doku und Doku-nahe Dateien ändern.** Kein Feature-Code, keine `{% schema %}`-Änderungen,
   keine Template-JSONs. Code-Schulden werden als Issues/Follow-ups notiert, nicht mitgefixt.
5. **Merchant-owned Dateien im Scan tabu.** In Shopify-Repos: `config/settings_data.json`,
   `templates/*.json`, `sections/*-group.json` werden im Scan nicht angefasst. Ob sie auch bei
   Feature-Arbeit tabu sind, entscheidet das Frage-Gate für das jeweilige Projekt.
6. **Eine Quelle.** Ergebnis ist **eine** verbindliche Regeldatei (üblich: `AGENTS.md`). Mirror
   (z. B. `.github/*-instructions.md`, `.cursor/rules/`) verweisen darauf, statt zu duplizieren.
7. **Git-Operationen respektieren.** Feature-Branch von `main`, Commit, PR. Keine Branches löschen,
   keine Remotes „aufräumen", kein Push aufs Live-Theme.

## Zeitplan

| Phase | Dauer | Ergebnis |
|---|---|---|
| 1 Bestandsaufnahme | 10 min | Liste der Doku-Quellen, Branch-/Tool-Zustand |
| 2 Automatischer Scan | 10–15 min | Rohbefunde (Checks, Greps, Zähler) |
| 3 Claims prüfen | 10 min | Doku-Aussagen gegen Repo verifiziert |
| 4 Konfliktmatrix | 10 min | Doku↔Doku- und Doku↔Code-Widersprüche |
| 5 Randbedingungen | 10 min | Templates/Metafelder/Integrationen/Sprache/Build |
| 6 Frage-Gate | 10 min | freigegebene Entscheidungen |
| 7 Doku-Update | 15 min | neue/bereinigte Doku im Branch |
| 8 Verifikation + PR | 10 min | PR mit Diff-Nur-Doku |

Zeitbox: **90 Minuten**. Lieber mit Lücken und offenen Fragen enden als mit erfundener Vollständigkeit.

## Phase 1 – Bestandsaufnahme

```bash
pwd; git rev-parse --abbrev-ref HEAD; git status --porcelain
git remote -v; git log --oneline -5
ls -a                     # Agenten-Doku, CI, Tooling
ls -1 .cursor/rules .github 2>/dev/null
wc -l AGENTS.md README.md ./*.md .github/*-instructions.md 2>/dev/null
```

Doku-Quellen, die gesucht werden: `AGENTS.md`, Brücken-Dateien einzelner Agenten im Repo-Root (`<AGENT>.md`), `.cursorrules`,
`.cursor/rules/*.mdc`, `.github/*-instructions.md`, `README.md`, `CONTRIBUTING.md`,
`release-notes.md`, `docs/`. Für jede notieren: **Branch** (liegt sie in `main`?), **Größe**,
**Rolle**, **Alter** (`git log -1 --format='%ad' -- <datei>`).

## Phase 2 – Automatischer Scan

**Shopify-Theme:**

```bash
shopify theme check -o json > /tmp/themecheck.json   # Baseline: Errors/Warnings je Check
ls -1 sections blocks snippets assets templates locales | head -100
grep -rl "<style" sections blocks snippets            # Inline-CSS-Kandidaten
grep -rc 'style="' sections blocks snippets | grep -v ':0'
grep -rl "{% stylesheet %}" sections blocks snippets   # tatsächliche CSS-Ablage
grep -rhE "metafields\.custom\.[a-z0-9_]+" sections blocks snippets templates \
  | grep -oE "custom\.[a-z0-9_]+" | sort | uniq -c     # Abhängigkeiten auf Admin-Daten
grep -c '"custom_liquid"' templates/*.json            # Editor-Bypässe
grep -rn "customer.b2b?" sections blocks snippets     # Projektlogik
grep -rnE '[äöüÄÖÜß]' sections blocks snippets --include=*.liquid | head -30
```

**Shopify-App / generisch:** `package.json` (Scripts, Dependencies), Lockfile,
`tsconfig.json`, CI-Dateien (`.github/workflows`), Test-Setup, Linter/Formatter-Konfiguration,
`prisma`/`migrations`, App-Toml. Dieselbe Logik: Was ist real vorhanden, was behauptet die Doku?

## Phase 3 – Claims der Doku prüfen

Für jede konkrete Aussage in der Doku ein Häkchen oder einen Befund:

| Prüfung | Beispiel | Wie |
|---|---|---|
| Pfad existiert | „`sections/main-collection.liquid` ist zentral" | `test -e` |
| Datei-/Branch-Aussage | „Feature X ist in `main` gemergt (PR #N)" | `git log --merges --grep='#N'`, `git merge-base` |
| Commit-/Datumsangaben | „Redesign seit 20.09.2026" | `git log --format='%h %ad %s' --date=short` |
| Rollen/Rechte | „private Blocks mit `_`-Präfix" | Präfixe + `presets` in den Blöcken zählen |
| Tool-Aussagen | „`npm run build:schemas`" | `package.json` prüfen — existiert das Script? |
| Externe Tools | Jira/Confluence/Trello | **nur extern prüfbar** markieren |
| Branch-Zustand | „Branch X ist veraltet" | `git rev-list --left-right --count main...X` |

Fällt eine Aussage, ist das ein Befund **P1** (die Doku behauptet Falsches) und wird im Frage-Gate
zur Korrektur vorgeschlagen.

## Phase 4 – Konfliktmatrix

Template für den Bericht:

| # | Thema | Doku A sagt | Doku B / Code sagt | Beleg | Auflösung |
|---|---|---|---|---|---|
| 1 | CSS-Ablage | „nur `projekt-custom.css`" | 79 Dateien mit `{% stylesheet %}`, `base.css` 124 KB | `grep -rl`, `.cursor/rules/blocks.mdc:39` | **offene Frage** → entschieden: scoped `{% stylesheet %}` + base.css + projekt-custom.css |

Konfliktarten: Doku ↔ Code, Doku ↔ Doku, Doku ↔ Git-Historie, Doku ↔ Tooling. Jeder Konflikt
bekommt genau eine Auflösung: *entschieden* (mit Antwort des Auftraggebers) oder *offen (Frage)*.

## Phase 5 – Randbedingungen ableiten

Diese Liste ist der Kern des Scans — Dinge, die der Agent wissen muss, die aber selten irgendwo
stehen:

- **Varianten statt Singular:** mehrere Templates/Flows für denselben Zweck
  (z. B. drei Produktseiten-Templates: Standard und zwei Versandvarianten).
- **Datenabhängigkeiten außerhalb des Repos:** Metafelder/Metaobjekte, Navigation, Markets,
  Steuern, App-Block-IDs — mit `!= blank`-Absicherung und Admin-Hinweis.
- **Integrations-Richtung:** schreibt ein externes System ins Repo (Shopify-Admin per
  GitHub-Integration)? Dann: vor Arbeit pullen, Bot-Commits einordnen.
- **Build/Test-Realität:** Was ist die tatsächliche Verifikation? (z. B. nur `theme check` +
  manuell; keine CI, keine Tests.)
- **Sprache:** Storefront-Sprache, Editor-Sprache, Commit-Sprache, Code-Sprache — sauber trennen.
- **Generierte/verworfene Artefakte:** Design-Handoff, `*.local.md`, generierte Blöcke mit
  Prompt-Kommentar, tote Branches.

## Phase 6 – Frage-Gate (der wichtigste Schritt)

Regeln:

- **Maximal 4 Fragen** pro Runde, jede mit 2–3 Optionen, Empfehlung zuerst, Auswirkung in einem Satz.
- Fragen entstehen nur aus **Konflikten oder echten Entscheidungen**, nicht aus Neugier.
- Keine Frage stellen, deren Antwort belegbar ist — dann selbst belegen.
- Antworten protokollieren (Tabelle: Frage → Entscheidung → Konsequenz für die Doku).
- Kommt keine Antwort: die betroffene Regel bleibt **offen** und wird im Bericht als „ungeklärt,
  nicht angenommen" geführt — niemals stillschweigend gesetzt.

Typische Fragen: Welche Doku-Datei ist SSoT? Welche Mirror bleiben? Welche Styling-Regel gilt?
Wie streng ist die Locale-Pflicht? Soll in `main` oder per PR geliefert werden?

## Phase 7 – Doku-Update

Zielstruktur (Theme/App):

| Datei | Aufgabe |
|---|---|
| `AGENTS.md` | **einzige SSoT**: Stack, Projekt-Kontext, Projekt-Randbedingungen, Conventions, Hard Rules, DoD, Doku-Landschaft, bekannte Abweichungen |
| `.github/*-instructions.md` | Einstieg + Verweis auf AGENTS.md, keine Regelkopie |
| `.cursor/rules/*.mdc` | als **generisch/upstream** kennzeichnen; veraltete Build-Schritte korrigieren |
| `README.md` | Projekt-Übersicht, Setup, Kommandos, Struktur, Verweis auf AGENTS.md |
| Brücken-Datei je Agent (`<AGENT>.md`) | nur wenn ausdrücklich gewünscht — dann dünner Wrapper (`@AGENTS.md`) + Tool-Spezifika, **nie** Vollspiegel |

Pflicht-Inhalte für `AGENTS.md`:

1. Stack + ehrliche Build-/Test-Realität
2. Projekt-Kontext (Kunde, Sprachen, aktuelle Phase, Basen)
3. Projekt-Randbedingungen (Varianten, externe Daten, Integrations-Richtung)
4. Dateiorganisation + Styling-Ablage + Locales-Regel
5. Hard Rules (im Frage-Gate bestätigte merchant-owned Dateien, kein Live-Push, keine Credentials, Admin-Aufgaben)
6. Definition of Done (prüfbare Punkte, inkl. „Linter ohne neue Befunde")
7. Doku-Landschaft (wo gilt was, was ist upstream, was ist Arbeitsmaterial)
8. „Bekannte Abweichungen" (Technikschuld als *nicht nachahmen* markiert)

Regeln für den Text: kurz, imperativ, keine Duplikate zwischen Abschnitten, jede harte Regel mit
Begründung in einem Halbsatz. Auf keinen Fall Regeln erfinden, die der Auftraggeber nicht bestätigt hat.

## Phase 8 – Verifikation und PR

```bash
git checkout -b docs/<thema>            # von main, nie direkt auf main
# ... Doku schreiben ...
shopify theme check -o json | diff <(Baseline) -   # bei Theme-Repos: Zahlen unverändert
git diff --stat main..HEAD                          # nur Doku-Dateien?
git add -A AGENTS.md README.md .github .cursor
git commit -m "Doku: <was> ..."
git push -u origin docs/<thema>
gh pr create --base main --fill   # Body: Warum, Entscheidungen, Änderungen, Nicht geändert, Testplan
```

PR-Body-Pflicht: **Entscheidungen aus dem Frage-Gate**, **Nicht-Ziele** (bewusst nicht geändert),
Testplan, Hinweis auf den Scan-Bericht.

## Phase 9 – Bericht und Follow-ups

Bericht als Markdown (z. B. `projekt-scan-<datum>.md`, untracked oder in `docs/`):

1. Scope, Datum, Branch, Werkzeuge
2. Kurzfazit + Ampel je Bereich
3. Befunde nach Severity mit Beleg
4. Doku-Inventar + Konfliktmatrix
5. Projekt-Randbedingungen
6. Nicht geprüft / nur extern prüfbar
7. Empfohlene Reihenfolge
8. Entscheidungen aus dem Frage-Gate

Code-Schulden aus dem Scan werden zu **Issues** (Akzeptanzkriterien, Basis-Branch `main`), nicht in
den Doku-PR gemischt.

## Anti-Muster

- Aus einem Beispiel eine Konvention ableiten („eine Section nutzt `{% stylesheet %}`, also alle").
- Upstream-README/-Release-Notes als Projektdoku behandeln.
- „Veraltete" Branches löschen, ohne zu prüfen, ob ungemergte Commits darin liegen.
- Tool-Aussagen aus dem Gedächtnis übernehmen, statt das Script/die Datei zu prüfen.
- Code-Verstöße „nebenbei" mitfixen — der Doku-PR muss als Doku-PR reviewbar bleiben.
- Externe Tools (Jira, Confluence, Trello) als bestätigt darstellen, obwohl sie nicht im Repo liegen.
- Zwei Regeldateien gleichzeitig pflegen, die dann auseinanderlaufen.

## Wann nicht

- PR gegen Issue/Spec prüfen → `km-pr-review`
- Feature umsetzen → `km-theme-feature` / `km-app-feature`
- Barrierefreiheit bewerten → `km-a11y-audit`
- Live-Website-Usability → ein Usability-Audit-Skill, falls installiert

## Referenzlauf

Horizon-Theme eines Kunden: mehrere konkurrierende Doku-Quellen, drei harte Widersprüche
(CSS-Ablage, `config/settings_data.json`, falsche PR-Nummer), über ein Dutzend Metafeld-Abhängigkeiten,
mehrere Produktseiten-Templates und viele `custom_liquid`-Blöcke. Frage-Gate: 4 Entscheidungen (eine SSoT ohne
Brücken-Vollspiegel, realitätsnahe CSS-Regel, Feature-Branch + PR, Skill global installieren).
Ergebnis: `AGENTS.md` deutlich erweitert um Randbedingungen, Mirror-Dateien zu Verweisen reduziert.
