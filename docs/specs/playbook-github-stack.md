# Spec: Vollständiges Playbook auf dem GitHub-Stack

| | |
|---|---|
| **Epic** | #43 |
| **Status** | Freigegeben (am 2026-11-28 von Kevin Metzdorf) |
| **Version** | 1.0 |
| **Bereich** | Playbook (Skills, Doku, Vorlagen, Skripte) |

## 1. Ziel

Das Playbook deckt den ganzen Weg einer Kundenanfrage ab: von der Nachricht in Teams, Mail oder Slack bis zum geprüften Feature im Live-Shop. Jeder Schritt hat einen Skill oder eine Doku-Stelle. Alles läuft über GitHub (Issues, Projects, PRs). Slack ist nur Notizblock und Meldekanal. Die Shopify Factory ist ein Teil des Ablaufs. Alles, was der Kunde lesen soll, geht als secret Gist in einfacher Sprache raus, verständlich ohne technisches Vorwissen.

Anlass: Der Skill-Check vom 2026-11-28 fand Lücken (Anfrage aufnehmen, Aufwand schätzen, Release einzelner Features), einen falschen EGM-Einsatz in `km-bugfix` und Skills, die in Claude Code fehlen.

## 2. Erfolg

- Eine neue Kundenanfrage lässt sich ohne Zusatzwissen vom ersten Kontakt bis zum Release mit den Skills abarbeiten.
- Kein Skill und keine Doku verweist auf awork, Jira oder EGM als Teil des Standardablaufs.
- `./scripts/check-skills.sh` und die CI sind grün.

## 3. Umfang

**Enthalten**
- Aufräumen: `km-bugfix`, `km-pr-review`, `km-theme-feature`, Labels, README (#42), `km-project-scan` ins Repo.
- Kundenkommunikation über secret Gists in einfacher Sprache (Schreibregeln in `docs/kunde.md`, Veröffentlichung mit `scripts/publish-kundenfassung.sh`).
- Neue Skills: `km-intake`, `km-estimate`, `km-release`.
- Neue Issue-Formulare: „Anfrage“ und „Entscheidung“.
- Werkzeuge: GitHub Project anlegen (Skript), Slack als Notiz- und Meldekanal (Doku).
- Factory: `to-factory` und `factory-setup` ziehen ins Playbook, Doku `docs/factory.md`.
- `docs/prozess.md`, `docs/kunde.md` und `README.md` neu gefasst.

**Nicht enthalten (Nicht-Ziele)**
- EGM (Elephant-Goldfish Model). Das Plugin darf von Hand genutzt werden, ist aber kein Schritt im Ablauf (Entscheidung 2026-11-28: Kosten, nur vom Nutzer startbar, eigene Skills decken es ab).
- awork, Jira, Confluence als Standard (Confluence bleibt optional wie bisher).
- Der Factory-Runner (Dienst, Docker-Image, VPS). Er bleibt im Repo `ShopifyFactory`.
- Zeiterfassung, Rechnungen, Verträge.
- Bestehende Projekt-Repos umstellen. Das geschieht je Projekt beim nächsten Start.

## 4. Ist-Zustand

- Phasen 1–6 in `docs/prozess.md`, beginnend bei „Anforderung“. Keine Phase für Anfrage/Schätzung vor der Spec und keine für Release danach.
- `km-bugfix` verlangt ein `egm-review`, das ein Agent nicht starten kann und das Design-Dokumente statt Code prüft (nicht committet auf `main`).
- `km-pr-review` sagt nicht, dass das Review in einem frischen Kontext laufen soll.
- `km-theme-feature` widerspricht Projektregeln (Locales, `settings_data.json`), ohne den Vorrang von `AGENTS.md` zu nennen.
- `km-a11y-audit` ist im Repo, fehlt aber im README (#42).
- `factory:*`-Labels liegen nicht committet in `labels.yml`. Die Factory-Skills liegen im Repo `ShopifyFactory/local-skills`.
- Entscheidungen haben keinen festen Ort.

## 5. Anforderungen & Akzeptanzkriterien

### 5.1 Aufräumen (PR 1)

- [ ] **AK-1.1** **Gegeben** ein Bugfix-PR, **wenn** `km-bugfix` Abschnitt 4 gelesen wird, **dann** verlangt er ein Review mit `km-pr-review` in einem frischen Subagenten und erwähnt EGM nicht.
- [ ] **AK-1.2** **Gegeben** `km-pr-review`, **wenn** ein Agent ihn ausführt, **dann** steht dort, dass das Review in einem frischen Kontext ohne Gesprächsverlauf läuft und das Ergebnis im PR festgehalten wird.
- [ ] **AK-1.3** **Gegeben** `km-theme-feature`, **wenn** eine Regel des Skills `AGENTS.md` widerspricht, **dann** sagt der Skill ausdrücklich, dass `AGENTS.md` gilt.
- [ ] **AK-1.4** **Gegeben** `labels.yml`, **wenn** `sync-labels.sh` läuft, **dann** entstehen zusätzlich `factory`, die zehn `factory:*`-Labels, `decision` und `anfrage`.
- [ ] **AK-1.5** **Gegeben** das README, **wenn** man die Skill-Tabelle liest, **dann** steht jeder Ordner unter `skills/` darin (schließt #42).
- [ ] **AK-1.6** **Gegeben** `km-project-scan` (bisher nur lokal in `~/.agents/skills`), **wenn** PR 1 gemergt ist, **dann** liegt der Skill unter `skills/km-project-scan/`, besteht `check-skills.sh` und wird von `install-skills.sh` verlinkt.

### 5.2 Neue Skills (PR 2)

- [ ] **AK-2.1** **Gegeben** eine Kundennachricht (Teams, Mail oder Slack), **wenn** `km-intake` läuft, **dann** entsteht ein Issue „Anfrage“ mit Quelle, Datum, Wortlaut-Zusammenfassung, Einordnung (Bug · Feature · Change Request · Beratung) und nächstem Skill.
- [ ] **AK-2.2** **Gegeben** eine Anfrage „Funktion wie auf Shop X“, **wenn** `km-intake` läuft, **dann** hält das Issue fest: beobachtetes Verhalten, ob Theme-Code oder App (mit Beleg oder „ungeprüft“), betroffene Seiten und Geräte.
- [ ] **AK-2.3** **Gegeben** offene Punkte, **wenn** `km-intake` Rückfragen erzeugt, **dann** stehen sie in einer Kundenfassung nach den Gist-Schreibregeln (AK-5.5), und es gibt eine kurze Begleitnachricht mit dem Gist-Link zum Kopieren in Teams, Mail oder Slack.
- [ ] **AK-2.4** **Gegeben** eine eingeordnete Anfrage, **wenn** `km-estimate` läuft, **dann** gibt es eine Schätzung je Teil (Umsetzung, QA, Rollout, Admin-Arbeit) als Spanne in Stunden mit Annahmen und Risiken, intern im Issue.
- [ ] **AK-2.5** **Gegeben** eine Schätzung, **wenn** `km-estimate` die Kundennachricht schreibt, **dann** ist sie eine Kundenfassung nach den Gist-Schreibregeln (AK-5.5): was passiert, was es braucht, was freigegeben werden muss. Sie ordnet jeden Punkt einer Gruppe zu (entschieden · offen bei uns · ungeklärt) und verspricht nichts Ungeprüftes. Stunden und Preise stehen nicht im Gist.
- [ ] **AK-2.6** **Gegeben** ein gemergtes Feature, **wenn** `km-release` läuft, **dann** gibt es eine Abnahme-Liste für den Kunden im Preview als Kundenfassung nach den Gist-Schreibregeln (AK-5.5), ein `admin-task`-Issue für die Live-Schaltung, einen kurzen Test nach der Live-Schaltung und den Rückweg.
- [ ] **AK-2.7** **Gegeben** `km-release`, **wenn** der Agent ihn ausführt, **dann** veröffentlicht er nie selbst ein Theme und pusht nie auf ein Live-Theme.
- [ ] **AK-2.8** **Gegeben** die Issue-Formulare, **wenn** ein Issue angelegt wird, **dann** gibt es „Anfrage“ (Label `anfrage`) und „Entscheidung“ (Label `decision`: Frage, Entscheidung, Begründung, wer, wann, Beleg).

### 5.3 Werkzeuge (PR 3)

- [ ] **AK-3.1** **Gegeben** ein Projekt-Repo, **wenn** `scripts/setup-project.sh owner/repo` läuft, **dann** existiert ein GitHub Project mit den Status-Spalten aus `docs/prozess.md` (inkl. Anfrage und Release) und den Feldern `Typ`, `Bereich`, `Aufwand`, verknüpft mit dem Repo. Ein zweiter Lauf legt nichts doppelt an.
- [ ] **AK-3.2** **Gegeben** `docs/werkzeuge.md`, **wenn** man Slack einrichtet, **dann** stehen dort: ein Notizkanal je Kunde, die GitHub-App-Abos für Issues, PRs, Reviews und CI, und die Regel „Was in Slack entschieden wird, kommt als Kommentar oder Entscheidungs-Issue nach GitHub“.

### 5.4 Factory (PR 4)

- [ ] **AK-4.1** **Gegeben** `install-skills.sh`, **wenn** es läuft, **dann** sind `to-factory` und `factory-setup` aus `km-playbooks/skills/` installiert, in der Fassung für GitHub Issues.
- [ ] **AK-4.2** **Gegeben** `docs/factory.md`, **wenn** man ein Issue übergeben will, **dann** stehen dort Voraussetzungen, Labels und ihre Bedeutung, Board-Spalten, wer was entscheidet (Merge immer der Mensch) und der Verweis auf das Repo `ShopifyFactory` für den Runner.
- [ ] **AK-4.3** **Gegeben** das Repo `ShopifyFactory`, **wenn** PR 4 gemergt ist, **dann** enthält es keine eigenen Kopien der Skills mehr, sondern verweist auf `km-playbooks` (eigener PR dort).

### 5.5 Prozess und Doku (je PR mitgezogen)

- [ ] **AK-5.1** **Gegeben** `docs/prozess.md`, **wenn** man den Ablauf liest, **dann** beginnt er mit Phase 0 „Anfrage“ (`km-intake`, `km-estimate`) und endet mit „Release“ (`km-release`). „Wann voll, wann schlank“ nennt den Weg für Einzel-Features.
- [ ] **AK-5.2** **Gegeben** `docs/prozess.md`, **wenn** man nach Entscheidungen sucht, **dann** steht dort: Entscheidungen sind Issues mit Label `decision`, PRs nennen die Nummern.
- [ ] **AK-5.3** **Gegeben** `docs/kunde.md`, **wenn** man eine Kundennachricht schreibt, **dann** stehen dort die Kommunikationsregeln (drei Gruppen, Primärquelle prüfen, Entschiedenes nicht wieder öffnen, eigene Planänderungen als Änderung benennen, keine Schuld, kurz und ohne Fachbegriffe) und die Eingangskanäle Teams, Mail, Slack.
- [ ] **AK-5.5** **Gegeben** eine Kundenfassung (Rückfragen, Schätzung, Spec, Status, Abnahme), **wenn** sie veröffentlicht wird, **dann** ist sie ein secret Gist über `scripts/publish-kundenfassung.sh` und folgt den Schreibregeln in `docs/kunde.md`: kurze Sätze, Alltagswörter, kein Fachbegriff ohne Erklärung, oben „Was wir von Ihnen brauchen“, Ja/Nein-Fragen wo möglich, keine Preise, Repo-Pfade oder internen Notizen.
- [ ] **AK-5.4** **Gegeben** das ganze Repo, **wenn** man nach `awork`, `Jira` und `egm` sucht, **dann** kommen sie nur in Nicht-Zielen, in der Historie oder als „nicht verwenden“ vor.

### 5.6 Querschnitt

- [ ] `./scripts/check-skills.sh` grün (Frontmatter, Sperrliste, Verweise).
- [ ] Jeder neue Skill hat `name`, `description` mit „Verwenden, wenn …“ und „Nicht für …“, und nennt seine Ausgabe.
- [ ] Jeder PR hat ein Review durch einen frischen Subagenten mit `km-pr-review`; Kevin merged.

## 6. Code vs. Shopify Admin

Kein Shopify-Bezug in diesem Epic. Handarbeit außerhalb des Repos:

| Im Repo | Von Hand (`admin-task`) |
|---------|-------------------------|
| Skills, Doku, Vorlagen, Skripte | `install-skills.sh` lokal ausführen |
| | GitHub-App in Slack installieren und Kanäle abonnieren |
| | Labels und Project in bestehenden Repos anlegen (je Projekt) |

## 7. Abhängigkeiten & Risiken

- Die Sperrliste von `check-skills.sh` kann werkzeugspezifische Begriffe in den Factory-Skills melden (z. B. Kimi). Dann werden die Skills neutral formuliert.
- `gh project` braucht den Scope `project` (`gh auth refresh -s project`).
- Der Factory-Runner auf `main` von `ShopifyFactory` arbeitet mit GitHub Issues. Die awork-Fassung liegt archiviert auf `archive/awork-umstellung-2026-11-28` und wird nicht fortgeführt.
- Laufende Projekte (z. B. Lüttje Lage mit awork) behalten ihren Weg bis zum nächsten Projektstart.

## 8. Offene Fragen

| # | Frage | Antwort | Wer / Datum |
|---|-------|---------|-------------|
| 1 | Gehört `km-project-scan` (nur lokal in `~/.agents/skills`) ins Repo? | Ja, ins Repo (AK-1.6) | Kevin, 2026-11-28 |

## 9. Annahmen

- Kunden brauchen kein GitHub-Konto. Sie bekommen einen Gist-Link mit kurzer Begleitnachricht, die Kevin über Teams, Mail oder Slack verschickt.
- Schätzungen sind intern. Preise gehen nicht in Issues oder Gists.
- Slack ist privat (eigener Workspace); dort stehen keine Kundendaten, die nicht auch im Issue stehen dürften.

## 10. Änderungshistorie

| Version | Datum | Änderung |
|---------|-------|----------|
| 0.1 | 2026-11-28 | Entwurf nach Skill-Check und Abstimmung mit Kevin |
| 1.0 | 2026-11-28 | Freigegeben von Kevin (Chat, Claude-Code-Sitzung) mit zwei Ergänzungen: `km-project-scan` ins Repo (AK-1.6), Kundenkommunikation über Gists in einfacher Sprache (AK-2.3, 2.5, 2.6, 5.5) |
