# Start-Prompts

Kopierfertige Einstiege. Die Skills liefern die Details; der Prompt nennt nur Situation und Eingaben.

Die Prompts sind normale Sprache und funktionieren in jedem unterstützten Coding-Agenten. Wie man einen Skill je Agent ausdrücklich aufruft, steht in [`docs/agenten.md`](agenten.md).

## Neue Kundenanfrage (Teams, Mail, Slack)

```
Nutze km-intake. Quelle: <Teams/Mail/Slack>, Eingang <Datum>. Nachricht:
<Text einfügen>
Ordne ein, analysiere ggf. den Vorbild-Shop <URL>, schreib die Rückfragen als Kundenfassung und leg das Anfrage-Issue an.
```

## Aufwand schätzen

```
Nutze km-estimate für Issue #<nr>. Schätze je Teil als Spanne und schreib die Kundenfassung ohne Stunden und Preise.
```

## Neue Anforderung → Spec

```
Nutze km-sdd-spec. Kunde: <Name>. Anforderung:
<Text, Mail, Gesprächsnotizen einfügen>
Erstelle Epic, Spec-Entwurf unter docs/specs/<thema>.md und die offenen Fragen. Noch keine Issues anlegen.
```

## Kundenfassung als Gist veröffentlichen (Standard)

```
Nutze km-sdd-spec. Erzeuge aus docs/specs/<thema>.md, Version <x>, eine kundenlesbare Fassung (EXTERN):
ohne API-Versionen, Repo-Pfade, Abschnitt „Code vs. Admin“ und interne Aufwände; Kriterien als
„Wenn/Dann“, Voraussetzungen aus „Gegeben“ erhalten. Veröffentliche sie als secret Gist:
Datei kundenfassung-<thema>-v<x>.md, Titel
„<Kunde/Projekt> – <Thema> · Stand <JJJJ-MM-TT> · v<Version>“:
gh gist create --secret --desc "<Titel>" kundenfassung-<thema>-v<x>.md
Link und Stand ins Epic #<nr> als Freigabe-Beleg eintragen. Kein public Gist.
Ohne gh: Markdown und die Schritte zum Anlegen ausgeben. Noch keine Umsetzungs-Issues anlegen.
Komfort im km-playbooks-Checkout: ./scripts/publish-kundenfassung.sh \
  --kunde "<Kunde/Projekt>" --thema "<Thema>" --version <x> --datei <pfad.md>
(prüft die EXTERN-Regeln, legt den secret Gist an und gibt die URL aus).
```

## Kunden-Update als Gist (Audit, offene Punkte, Status)

```
Nutze km-sdd-spec. Fasse <Audit / offene Punkte / Status> für den Kunden als Markdown zusammen
(ohne interne Notizen, Repo-Pfade, Tokens) und veröffentliche es als secret Gist
„<Kunde/Projekt> – <Thema/Art> · Stand <JJJJ-MM-TT>“. Link mit kurzer Begleitnachricht über den Kanal des Kunden (Teams, Mail oder Slack).
Kein public Gist; bei vertraulichen Inhalten PDF/Mail.
```

## Spec in Epic eintragen

```
Nutze km-sdd-spec. Trage den vollständigen Spec-Text aus docs/specs/<thema>.md, Version <x>,
in Epic #<nr> ein: Abschnitte 1–10, mit Versionsnummer und Link zum Dateipfad.
Die Datei bleibt die Quelle, das Epic-Issue ist die sichtbare Kopie. Bei Versionsänderungen
den Spec-Text im Epic mit derselben Version aktualisieren. Noch keine Umsetzungs-Issues anlegen.
```

## Freigabe eintragen

```
Nutze km-sdd-spec. Kunde hat die Spec docs/specs/<thema>.md freigegeben:
Version <x>, von <Name>, am <Datum>, Nachweis <Gist-URL + Stand/Revision, Mail-Datum mit Link, Wortlaut aus Teams/Slack mit Datum und Absender-Rolle oder Confluence-Link (optional)>.
Trage wer, wann, Version und Nachweis ins Epic #<nr> ein und setze dessen Status im Project auf „Bereit“.
Steht der Spec-Text noch nicht vollständig im Epic, trage ihn dort ein (Abschnitte 1–10, mit Version).
Der Nachweis kann per Teams, Mail, Slack, Gist-Kommentar oder in Confluence (optional) entstanden sein. Noch keine Umsetzungs-Issues anlegen.
```

## Spec freigegeben → Issues

```
Nutze km-sdd-spec. Die Spec docs/specs/<thema>.md ist freigegeben (Version <x>).
Lege die Feature- und admin-task-Issues an, verlinke sie mit Epic #<nr> und setze sie im Project auf „Bereit“.
```

## Relaunch

```
Nutze km-relaunch. Ist-Stand: <Headless-Stack, URL, Repo>. Ziel: <Basis-Theme, z. B. Horizon>.
Starte mit der Inventur und liefere Spec-Entwurf + offene Fragen.
```

## Neue Section / Block

```
Nutze km-theme-feature für Issue #<nr>. Erst den Plan vorlegen und auf meine Bestätigung warten, dann umsetzen.
```

## App-Feature

```
Nutze km-app-feature für Issue #<nr>. Prüfe Scopes und API-Version, dann den Plan vorlegen und auf meine Bestätigung warten.
```

## An die Factory übergeben

```
Nutze to-factory für Issue #<nr>.
```

## Release (Theme)

```
Nutze km-release für PR #<nr>. Live-Theme per theme list prüfen, Duplikat als Preview, Abnahme-Liste als Kundenfassung, admin-task für die Veröffentlichung.
```

## Bug

```
Nutze km-bugfix für Issue #<nr>. Reproduzieren, Ursache benennen, minimal fixen.
```

## PR-Review

```
Nutze km-pr-review für PR #<nr>.
```

## Repo übernehmen

```
Nutze km-project-scan für dieses Repo. Erst Befunde und Konfliktmatrix, dann höchstens 4 Fragen, Doku erst nach meinen Antworten.
```

## Change Request

```
Der Kunde wünscht: <Text>. Prüfe gegen docs/specs/<thema>.md, ob das ein Change Request ist,
und entwirf ggf. ein Change-Request-Issue mit Auswirkung auf Aufwand und Spec.
```
