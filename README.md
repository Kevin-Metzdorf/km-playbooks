# km-playbooks

Zentrale Quelle für den Spec-Driven-Development-Prozess (SDD) von Kevin Metzdorf Ltd: GitHub-Vorlagen, Labels, Agent-Skills und Prozessdoku für Shopify-Theme- und App-Projekte. Die Skills folgen dem offenen [Agent-Skills-Standard](https://agentskills.io) und sind nicht an einen bestimmten Coding-Agenten gebunden.

## Inhalt

| Pfad | Zweck |
|------|-------|
| `docs/prozess.md` | Der SDD-Ablauf: Phasen, Gates, Board, wann voll / wann schlank |
| `docs/agenten.md` | Unterstützte Coding-Agenten: Status, Einrichtung, Besonderheiten |
| `docs/agenten-test.md` | Konformitätstest: sieben Tests mit Ja/Nein-Kriterien und Ergebnis-Tabelle je Agent |
| `docs/ci.md` | Einbindung der wiederverwendbaren Theme Check- und Lighthouse-CI |
| `docs/werkzeuge.md` | GitHub Projects (Skript `setup-project.sh`), Slack als Notiz- und Meldekanal, Entscheidungen als Issues |
| `docs/factory.md` | Shopify Factory im Ablauf: wann Factory, Labels und Board-Spalten, wer wann dran ist |
| `skills/km-sdd-spec/assets/spec-vorlage.md` | Vorlage für `docs/specs/<thema>.md` im Projekt-Repo (vorher `docs/spec-vorlage.md`) |
| `docs/kunde.md` | Kundensicht: Gist als Standard, Freigabeweg, Spec Sprint (Confluence optional) |
| `skills/km-sdd-spec/assets/confluence-spec-seite.md` | Kundenfassungsvorlage für Gist/Mail/Confluence (Confluence optional; vorher `templates/confluence/spec-seite.md`) |
| `docs/prompts.md` | Start-Prompts für jede Situation |
| `docs/beispiel-relaunch-headless-zu-native.md` | Ausgearbeitetes Beispiel |
| `templates/` | Dateien, die in Projekt-Repos kopiert werden (Issue-Formulare, PR-Vorlage, AGENTS.md-Abschnitt, Brücken `CLAUDE.md`/`GEMINI.md`) |
| `labels.yml` | Standard-Labels |
| `skills/` | Agent-Skills (Playbooks) pro Situation |
| `scripts/` | Installation der Skills, Übernahme der Vorlagen, Label-Sync, Veröffentlichen der Kundenfassung als Gist |

## Ablauf

Der Ablauf deckt den ganzen Weg ab: **Anfrage** aus Teams, Mail oder Slack (`km-intake`, `km-estimate`) → **Spec und Freigabe** (`km-sdd-spec`) → **Umsetzung** selbst oder durch die Shopify Factory (`to-factory`) → **Review** in frischem Kontext (`km-pr-review`) → **Release** über ein Duplikat des Live-Themes (`km-release`).

GitHub ist die einzige Quelle: Issues (inkl. Anfragen und Entscheidungen mit Label `decision`), GitHub Projects als Board, PRs. Alles, was der Kunde lesen soll, geht als secret Gist in einfacher Sprache raus; der Link kommt über den Kanal des Kunden. Slack ist Notizblock und Meldekanal. Jira, awork und EGM sind nicht Teil des Prozesses; Confluence ist optional. Details: [`docs/prozess.md`](docs/prozess.md), [`docs/werkzeuge.md`](docs/werkzeuge.md), [`docs/kunde.md`](docs/kunde.md).

## Skills

| Skill | Situation |
|-------|-----------|
| `km-intake` | Kundenanfrage aus Teams, Mail oder Slack aufnehmen: Vorbild-Shop analysieren, einordnen, Rückfragen als einfache Kundenfassung (secret Gist), Anfrage-Issue |
| `km-estimate` | Aufwand je Teil (Umsetzung, QA, Rollout, Admin) als Spanne schätzen, Kundenfassung ohne Stunden und Preise |
| `km-sdd-spec` | Anforderung → Spec mit Akzeptanzkriterien → Issues (Basis für alles) |
| `km-relaunch` | Relaunch / Replatforming, z. B. Headless → natives OS-2.0-Theme |
| `km-theme-feature` | Neue Section, Block oder Template im Theme |
| `km-app-feature` | Feature in einer Shopify-App (React Router, Admin GraphQL, Extensions) |
| `km-bugfix` | Schlanker Ablauf für Bugs und kleine Änderungen |
| `km-pr-review` | PR-Review gegen AGENTS.md und Akzeptanzkriterien |
| `km-tech-analysis` | Aufgabe vor der Umsetzung per Expertenblick schärfen: Methoden, Rohmaterial, Werkzeuge und Prüfinstanzen in die Aufgabenstellung einarbeiten (automatisch beim Schärfen von Aufgaben, auch manuell per `/km-tech-analysis`) |
| `km-change-request` | Kundenwunsch gegen freigegebene Spec: CR prüfen, Aufwand/Termin bewerten, CR-Issue + Freigabe, Spec aktualisieren |
| `km-release` | Gemergte Änderung live bringen: Abnahme im Preview (Gist), Live-Schaltung als `admin-task`, kurzer Test danach, Rückweg |
| `factory-setup` | Projekt-Repo einmalig für die Shopify Factory einrichten (`.factory/setup.json`, CI, Labels, Board, Server-Zuordnung) |
| `to-factory` | Freigegebenes Issue mit nummerierten Kriterien an die Factory übergeben (Label `factory`) |
| `km-a11y-audit` | Zeitboxiertes Barrierefreiheits-Audit (WCAG 2.2 AA) für ein Theme: Repo-Code, dann Live-URL, Bericht mit Kunden- und Rohfassung |
| `km-project-scan` | Belegter Repo-Scan vor der Arbeit: Randbedingungen erheben, Konfliktmatrix Doku ↔ Code, `AGENTS.md` nach Frage-Gate nachziehen |

## Einrichtung

```bash
# 1. Skills persönlich installieren: Symlinks nach ~/.agents/skills und ~/.claude/skills (Updates wirken sofort)
./scripts/install-skills.sh

# 2. Vorlagen in ein Projekt-Repo übernehmen (überschreibt nichts Bestehendes)
./scripts/apply-templates.sh /pfad/zum/projekt-repo

# 3. Labels im Projekt-Repo anlegen/aktualisieren (benötigt gh CLI, eingeloggt)
./scripts/sync-labels.sh owner/repo

# 4. GitHub Project mit Feldern anlegen und verknüpfen (Scope: gh auth refresh -s project)
./scripts/setup-project.sh owner/repo
```

Danach im Projekt-Repo den Abschnitt aus `templates/AGENTS.sdd-section.md` in die `AGENTS.md` übernehmen und auf das Projekt anpassen. `CLAUDE.md` und `GEMINI.md` (legt `apply-templates.sh` an) binden `AGENTS.md` nur ein; Regeln werden ausschließlich in `AGENTS.md` gepflegt.

## Kundenfassung als Gist veröffentlichen

Die Kundenfassung (Markdown) geht als **secret** Gist zum Kunden; das Skript prüft vorher die EXTERN-Regeln
(keine API-Versionen, Repo-Pfade, „Code vs. Admin“, AK-IDs, interne Aufwände, Zugangsdaten) und gibt die URL aus.

```bash
./scripts/publish-kundenfassung.sh \
  --kunde "Beispielkunde" --thema "Barrierefreiheits-Audit" --version 1.0 \
  --datei pfad/zur/kundenfassung.md --dry-run
# ohne --dry-run: prüft die EXTERN-Regeln, legt den secret Gist an und gibt die URL aus
```

Preise, Verträge und personenbezogene Daten prüft das Skript nicht – das bleibt eine bewusste Entscheidung
(dafür PDF/Mail oder der Confluence-Bereich des Kunden). Danach Gist-URL und Stand/Revision im Epic als
Freigabe-Beleg eintragen.

Für Theme-Repos können zusätzlich die CI-Vorlagen übernommen werden:
`./scripts/apply-templates.sh /pfad/zum/projekt-repo --theme`. Details stehen in
[`docs/ci.md`](docs/ci.md).

Mit `--skills` landen die Skills zusätzlich im Projekt-Repo (`.agents/skills/`, verlinkt aus `.claude/skills/`), damit Cloud-Agenten und andere Entwickler sie haben. Kombinierbar mit `--theme`.

Welche Coding-Agenten unterstützt sind und was je Agent zu beachten ist (Brücken, Rangfolge bei gleichnamigen Skills, Windows): [`docs/agenten.md`](docs/agenten.md).

## Regeln

- `AGENTS.md` des Projekt-Repos hat Vorrang vor allem hier.
- In Kunden-Orgs mit eigenen Vorlagen: deren Vorlagen nutzen, hier nur die Skills.
- Keine Zugangsdaten, Tokens oder Kundendaten in dieses Repo.
- Kundenfassungen nur als secret Gist (nie public) und ohne interne Abschnitte, Tokens oder personenbezogene Daten; Gist nicht löschen, solange er als Freigabe-Nachweis dient.
- Skills ändern: vor dem Commit `./scripts/check-skills.sh` ausführen (benötigt Ruby). Die CI prüft dasselbe im Job `skills`: Frontmatter nach dem Agent-Skills-Standard, Sperrliste werkzeugspezifischer Begriffe (`scripts/skills-sperrliste.txt`), Verweise auf Dateien.

## Lizenz

Dieses Projekt steht unter der [MIT-Lizenz](LICENSE).
