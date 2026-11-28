---
name: factory-setup
description: Richtet ein Projekt-Repo (Shopify-Theme oder -App) einmalig für die Shopify Factory ein – .factory/setup.json mit Pflicht-Checks, CI-Grundlage, Labels, Board, Server-Zuordnung. Verwenden, bevor das erste Issue mit to-factory übergeben wird. Nicht für die Übergabe einzelner Issues (to-factory) und nicht für Spec oder Umsetzung.
license: MIT
compatibility: "git, gh CLI, Shopify CLI. Zugriff auf den Factory-Server für die Repo-Zuordnung."
---

# Projekt-Repo für die Shopify Factory einrichten

Bereitet ein Shopify-Projekt-Repo so vor, dass die Factory daraus arbeiten kann: Pflicht-Checks
in `.factory/setup.json`, CI-Grundlage, Labels, Board, Voraussetzungen. Spec und Epic entstehen im
SDD-Prozess (km-sdd-spec) – das hier ist die technische Factory-Einrichtung.

## Voraussetzungen prüfen (sonst stoppen und dem Nutzer sagen)

- `AGENTS.md` im Repo: Stack (Theme oder App), Konventionen, Prüf-Befehle. Fehlt sie, zuerst
  anlegen – die Factory liest sie als bindende Quelle.
- Git-Repo mit Standard-Branch `main`, Projekt auf GitHub erreichbar (`gh` eingeloggt).

## 1. Art des Repos erkennen

- **Theme:** Verzeichnisse `sections/`, `snippets/`, `templates/`, `locales/`, `config/settings_schema.json`.
- **App:** `shopify.app.toml`, `app/`, `package.json` mit `@shopify/*`-Abhängigkeiten.
- Beides oder unsicher → eine Rückfrage mit Empfehlung, nicht raten.

## 2. `.factory/setup.json` anlegen

Im Repo-Root (nicht committen ohne Freigabe des Nutzers – Entwurf zeigen):

**Theme:**
```json
{
  "install": "npm ci",
  "checks": {
    "theme-check": "shopify theme check"
  }
}
```
`install` weglassen, wenn das Theme kein Node-Tooling hat. Zusätzliche Checks aus `AGENTS.md`
ergänzen (z. B. `"prettier": "prettier --check ."`).

**App:** Befehle aus `package.json`/`AGENTS.md` übernehmen:
```json
{
  "install": "npm ci",
  "checks": {
    "lint": "npm run lint",
    "typecheck": "npx tsc --noEmit",
    "test": "npm test",
    "build": "npm run build"
  }
}
```
Nur Checks eintragen, die im Repo auch existieren. Jeder eingetragene Check ist Pflicht – die
Factory akzeptiert einen Bau nur mit grünen Checks.

## 3. CI-Grundlage (Theme)

Für Theme-Repos die wiederverwendbaren Workflows des Playbooks einbinden
(`./scripts/apply-templates.sh <repo> --theme` im Playbook-Checkout) – Theme Check als
Pflicht-Check auf `main`. Für Apps die vorhandene CI prüfen, nichts doppeln.

## 4. Labels und Board

- Labels: `./scripts/sync-labels.sh owner/repo` im Playbook-Checkout (setzt inkl. der
  `factory`-Labels voraus, dass `labels.yml` aktuell ist).
- Board: `./scripts/setup-project.sh owner/repo` im Playbook-Checkout (Phasen als Spalten im Feld
  `Status`). Die Factory ergänzt beim ersten Start dort nur ihre zusätzlichen Spalten (`Neu`,
  `In Prüfung`, `Rückfrage`, `Abgelehnt`, `Abnahme`, `Fehlgeschlagen`) und das Feld `Schritt`. Ein Board je Repo
  (Entscheidung 2026-11-28); der Runner kennt derzeit nur ein Board in der Factory-Config
  (`project`), Board je Repo folgt im Factory-Repo. Bis dahin Factory-Karten nur auf dem
  eingetragenen Board.

## 5. Server-Seite

- Repo in der Factory-Config eintragen (auf dem VPS, im Checkout des Factory-Repos): `./scripts/add-repo.sh owner/repo`.
- Secrets auf dem VPS in `/etc/shopify-factory/secrets.env`: `SHOP_STORE`, `SHOP_ADMIN_TOKEN`
  (nur Dev-Store), optional `SHOP_PASSWORD`. `SHOPIFY_CLI_THEME_TOKEN` reicht der Runner derzeit
  nicht in den Job-Container weiter; nicht allein verwenden.
- Danach: `systemctl restart shopify-factory`.

## Abschluss

Checkliste zeigen: setup.json ✓, CI ✓, Labels ✓, Repo an Factory gebunden ✓, Secrets ✓.
Hinweis: „Das nächste freigegebene Issue übergibst du mit dem Skill `to-factory`."
