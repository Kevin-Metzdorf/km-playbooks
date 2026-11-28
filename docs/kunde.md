# Kundensicht: Was der Kunde sieht und tut

GitHub Issues sind der sichtbare Ablauf, die Kundenfassung geht als secret Gist raus, der Kanal des Kunden (Teams, Mail oder Slack) ist Versand- und Rückweg, Confluence optional. Der Kunde braucht dafür kein GitHub-Konto.

| Ort | Wer arbeitet dort | Was liegt dort |
|-----|-------------------|----------------|
| GitHub-Repo | Kevin, Agenten | Spec-Quelle (`docs/specs/`), Epic-Issue mit vollständigem Spec-Text und Freigabe-Nachweis, Feature-Issues, PRs, CI |
| GitHub Gist (Standard, secret) | Kevin schreibt, Kunde liest | Kundenfassung der Spec, Audits, offene Punkte, Status – Titel mit Kunde/Projekt und Stand; Spec-Fassungen zusätzlich mit Version |
| Kanal des Kunden: Teams, Mail oder Slack (Rückkanal) | beide | Anfragen, Freigaben, Rückfragen, Versand des Gist-Links |
| Confluence-Bereich des Kunden (optional) | Kevin schreibt, Kunde liest und gibt frei | Kundenfassung der Spec, offene Fragen, Freigaben, Change Requests |
| GitHub-Kommentar (optional) | Kunde mit GitHub-Zugriff | Fragen, Freigaben, Change Requests |

Der Standardweg zum Kunden ist ein secret Gist-Link mit kurzer Begleitnachricht über den Kanal des Kunden. Über denselben Kanal kommen Freigaben und Fragen zurück; Confluence und GitHub-Kommentare sind optional. Eine Freigabe aus Teams, Mail oder Slack wird mit Wortlaut, Datum und Absender-Rolle ins Issue übernommen; dann ist das Issue der Beleg. Ort: Spec-Freigabe im Epic, Abnahme im Feature-Issue, Change Request im CR-Issue.

## Ablauf aus Kundensicht

| Schritt | Kunde bekommt | Kunde tut | Dauer-Richtwert |
|---------|---------------|-----------|-----------------|
| 0 Anfrage | Rückfragen als Gist (Link über seinen Kanal) | Fragen beantworten | 1–3 Werktage |
| 1 Schätzung | Kundenfassung „Was passiert, was es braucht“ als Gist; Angebot getrennt (PDF/Mail) | Freigeben oder Rückfrage | – |
| 2 Spec-Entwurf (großes Vorhaben) | Kundenfassung v0.x als Gist mit „Offene Fragen“ | Fragen beantworten | 2–5 Werktage |
| 3 Freigabe | Spec v1.0 bzw. Feature mit Kriterien als Gist | „Freigegeben, v1.0“ über Teams, Mail, Slack oder Gist-Kommentar | – |
| 4 Umsetzung | Status-Update als Gist bei Bedarf | Nichts, außer bei Rückfragen | je Umfang |
| 5 Abnahme im Preview | Abnahme-Liste „Wenn Sie … tun, dann sehen Sie …“ mit Links | „Abgenommen“ oder Nummer + was nicht stimmt | – |
| 6 Veröffentlichung | Kurze Anleitung, welches Theme veröffentlicht wird | Theme veröffentlichen (oder Kevin nach schriftlicher Freigabe) | 5 min |
| 7 Nach dem Livegang | Kurzbericht des Tests | Nichts | – |

## Eingangskanäle

Kunden schreiben über **Teams, Mail oder Slack**. Jede Anfrage wird mit `km-intake` zu einem Issue „Anfrage“; was im Chat geklärt wird, kommt als Kommentar oder Entscheidungs-Issue (Label `decision`) nach GitHub. Der Kanal ist nie die Quelle.

## Kundenfassungen schreiben (secret Gist)

Alles, was der Kunde lesen soll – Rückfragen, Schätzung, Spec, Status, Abnahme-Liste –, geht als **secret Gist** raus, veröffentlicht mit `scripts/publish-kundenfassung.sh`, dazu eine Begleitnachricht von 2–3 Sätzen mit dem Link über den Kanal des Kunden. Der Kunde braucht kein technisches Vorwissen.

**Aufbau**
1. **Was wir von Ihnen brauchen** – Fragen, Freigaben, Material, nummeriert, ggf. mit Datum.
2. **Worum es geht** – das Ergebnis aus Sicht des Shop-Besuchers, in 2–4 Sätzen.
3. **Stand der Punkte** – jeder Punkt in genau einer Gruppe: *entschieden* (mit Datum und Quelle) · *offen bei uns* · *ungeklärt*.
4. Details nur, wenn nötig, darunter.

**Schreibregeln**
- Kurze Sätze, Alltagswörter. Jeder unvermeidbare Fachbegriff wird in einem Halbsatz erklärt („Metafeld – ein Zusatzfeld am Produkt“).
- Fragen möglichst als Ja/Nein oder Auswahl, mit Beispiel.
- Vor dem Schreiben die Primärquelle prüfen (Mail, Gesprächsnotiz, Freigabe), nicht nur die eigene Zusammenfassung. Gibt es nur unsere Zusammenfassung, das sagen.
- Entschiedenes und Freigegebenes nicht neu öffnen. Auf den vereinbarten Stand und vorhandene Funktionen verweisen; ein anderer Wunsch ist ein Change Request.
- Ändern wir unseren eigenen Plan, sagen wir das als Änderung mit Grund.
- Ziel ist ein richtiger Stand, nicht wer recht hatte: keine Schuldzuweisung, nichts auf den Kunden abwälzen.
- Nichts versprechen, was nicht geprüft ist.
- Nicht hinein: Stunden, Preise, Verträge, Repo-Pfade, API-Versionen, interne Notizen, personenbezogene Daten, Daten anderer Kunden.

## Regeln

- **Die Quelle ist das Repo.** Die Spec-Datei `docs/specs/<thema>.md` ist die Quelle. Das Epic-Issue trägt die freigegebene Spec vollständig als sichtbare Kopie mit derselben Versionsnummer, die Kundenfassung (secret Gist; alternativ Confluence, wenn der Kunde es nutzt, oder PDF/Mail bei vertraulichen Inhalten) ebenso. Wird die Spec im Repo geändert, wird die Version hochgezählt und Epic samt Kundenfassung aktualisiert.
- **Freigabe ist dokumentiert:** wer, wann, welche Version, welcher Nachweis (Gist-URL + Stand/Revision, Mail-Datum mit Link, übernommener Wortlaut aus Teams oder Slack mit Datum, oder Confluence-Link, falls genutzt). Der Nachweis steht im Epic-Issue bzw. beim Einzel-Feature im Feature-Issue; ohne diesen Eintrag ist Gate 3 nicht erfüllt.
- **Alles außerhalb der freigegebenen Version ist ein Change Request.** Der Kunde formuliert den Wunsch in seinem Kanal (Teams, Mail, Slack) oder als Kommentar (optional auch in Confluence), Kevin bewertet Aufwand und Termin, Kunde gibt frei, Spec bekommt neue Version. Kein Streit, ein Verwaltungsakt.
- **Technik bleibt im Repo.** Die Kundenfassung enthält keine API-Versionen, keinen Abschnitt „Code vs. Admin“, keine Repo-Pfade, keine internen Aufwände. Akzeptanzkriterien bleiben drin, weil der Kunde genau diese freigibt.
- **Kundenfassung ist ein secret Gist.** Titel `<Kunde/Projekt> – <Thema> · Stand <JJJJ-MM-TT> · v<Version>`, nie public; Link und Stand kommen ins Epic-Issue.
- **Vertraulichkeit:** Ein secret Gist ist nur linkgeschützt, nicht zugriffsgeschützt. Preise, Verträge und personenbezogene Daten gehören nicht hinein; dafür PDF/Mail oder der Confluence-Bereich des Kunden.
- **Lebenszyklus:** Gist nicht löschen, solange er als Freigabe-Nachweis dient; die finale Freigabe zusätzlich als PDF/Mail archivieren.
- **Der Vertrag verweist auf die Spec:** Im Einzelauftrag steht „Umfang: Spec <Thema> v1.0 vom <Datum>“.
- **Laufende Projekte:** Bestehende Projekte behalten den vereinbarten Kanal (Gist, Mail, optional Confluence oder GitHub), bis die nächste Spec startet. Für neue Specs gilt der Weg über das Epic-Issue.

## Produkt: Spec Sprint

Die Schritte 1–3 sind als **Spec Sprint** buchbar (Festpreis). Ergebnis: freigegebene Spec v1.0, Aufwandsschätzung, Issue-Liste. Damit kann jeder umsetzen: Kevin, ein anderer Entwickler oder eine KI. Bei Beauftragung der Umsetzung wird der Spec Sprint angerechnet.

Reihenfolge der Leistungen: Erstberatung → Spec Sprint → Umsetzung auf Stunden- oder Retainer-Basis.
