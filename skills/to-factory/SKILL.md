---
name: to-factory
description: Übergibt ein freigegebenes, spezifiziertes GitHub-Issue an die Shopify Factory (Label factory setzen), die es unbeaufsichtigt prüft, baut und abnehmen lässt. Verwenden, wenn ein Issue nummerierte Akzeptanzkriterien hat, freigegeben ist und das Repo für die Factory eingerichtet ist. Nicht für Issues mit needs-spec oder needs-approval und nicht für die Einrichtung (factory-setup).
license: MIT
compatibility: "gh CLI oder GitHub-MCP, git. Shopify Factory auf eigenem Server (Runner im Repo km-shopify-factory)."
---

# An die Shopify Factory übergeben

Übergibt ein fertiges, freigegebenes Issue an die Shopify Factory auf dem VPS. Die Factory
prüft es dann unbeaufsichtigt, entwickelt daraus einen Pull Request und lässt ihn unabhängig
abnehmen. Merge entscheidet immer der Mensch.

## Voraussetzungen (sonst nicht übergeben)

- Issue hat **nummerierte Akzeptanzkriterien** (AK-x, Gegeben/Wenn/Dann), einzeln mit Ja/Nein prüfbar.
- Keine Labels `needs-spec` oder `needs-approval`; bei Kundenarbeit liegt die Freigabe dokumentiert
  im Epic bzw. beim Einzel-Feature im Feature-Issue (wer, wann, Version, Beleg).
- `AGENTS.md` existiert im Repo (Stack, Konventionen, Prüf-Befehle) – sonst zuerst `factory-setup`.
- Optional aber empfohlen: Zeile `Spec: docs/specs/<thema>.md` im Issue-Text.

## Schritte

1. **Issue prüfen:** `gh issue view <nr> -R <repo> --json labels,body,title`. Kriterien vorhanden
   und freigegeben? Fehlt etwas, dem Nutzer sagen was – nichts übergeben.
2. **Spec auf main:** falls `Spec: docs/specs/...` im Issue steht, prüfen dass die Datei auf
   `origin/main` existiert und den Kriterien entspricht (`git fetch origin && git show
   origin/main:docs/specs/<datei>.md | head`). Abweichung → Hinweis, erst Spec/Kriterien angleichen.
3. **Doppelte Übergabe vermeiden:** Hat das Issue aus Schritt 1 schon `factory` oder ein
   `factory:*`-Label, ist es bei der Factory – nur den Link zeigen.
4. **Label setzen:** `gh issue edit <nr> -R <repo> --add-label factory`.
5. **Rückmeldung:** „Issue #<nr> ist bei der Factory. Prüfung läuft, Fortschritt siehst du am
   Label `factory:<status>` bzw. am Board. Rückfragen der Factory beantwortest du als Kommentar
   im Issue. Merge machst du am Ende selbst im PR."

## Wichtig

- Die Kriterien sind der Vertrag. Änderungen daran nur über den normalen Spec-Weg
  (km-change-request), nie „nebenbei" im laufenden Factory-Issue.
- Die Factory legt bei Bedarf `admin-task`-Issues an (Admin-Arbeit im Shopify-Admin) – die
  bleiben beim Menschen, die Factory baut nur den Code.
