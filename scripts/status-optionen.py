#!/usr/bin/env python3
"""Baut die GraphQL-Mutation für die Status-Spalten eines GitHub Projects (genutzt von setup-project.sh).

Eingabe über Umgebungsvariablen: PHASEN ("Name:FARBE,…"), NEU ("true"/"false"),
VORHANDEN (JSON-Liste der Optionen mit id, name, color, description), STATUS_ID.
Ausgabe: die Mutation, oder eine leere Zeile, wenn nichts zu ändern ist.
Reihenfolge: Phasen wie in PHASEN, andere vorhandene Optionen vor der letzten Phase; vorhandene behalten ihre ID.
Selbsttest ohne Netzwerk: python3 scripts/status-optionen.py --selbsttest
"""
import json
import os
import sys


def mutation(vorhanden, phasen_text, neu, status_id):
    phasen = [p.rsplit(":", 1) for p in phasen_text.split(",")]
    namen = [n for n, _ in phasen]
    alt = {} if neu else {o["name"]: o for o in vorhanden}

    def eintrag(name, farbe):
        o = alt.get(name)
        if o:
            return {"id": o["id"], "name": name, "color": o["color"], "description": o.get("description") or ""}
        return {"name": name, "color": farbe, "description": ""}

    soll = [eintrag(n, c) for n, c in phasen[:-1]]
    soll += [eintrag(o["name"], o["color"]) for o in vorhanden if o["name"] in alt and o["name"] not in namen]
    soll.append(eintrag(*phasen[-1]))
    if [o["name"] for o in soll] == [o["name"] for o in vorhanden]:
        return ""

    def opt(o):
        teile = ([f'id: {json.dumps(o["id"])}'] if "id" in o else []) + [
            f'name: {json.dumps(o["name"])}', f'color: {o["color"]}', f'description: {json.dumps(o["description"])}']
        return "{" + ", ".join(teile) + "}"

    return ('mutation { updateProjectV2Field(input: {fieldId: %s, singleSelectOptions: [%s]}) { clientMutationId } }'
            % (json.dumps(status_id), ", ".join(opt(o) for o in soll)))


def selbsttest():
    phasen = "Anfrage:GRAY,Bereit:PURPLE,Done:GREEN"
    standard = [{"id": "t", "name": "Todo", "color": "GRAY"}, {"id": "d", "name": "Done", "color": "GREEN"}]
    # Neues Project: Standardoptionen entfallen, nur Phasen in Reihenfolge, Farbe ohne Anführungszeichen.
    m = mutation(standard, phasen, True, "F")
    assert '"Todo"' not in m and m.index('"Anfrage"') < m.index('"Bereit"') < m.index('"Done"'), m
    assert "color: GRAY" in m and '"GRAY"' not in m, m
    # Vorhandenes Project mit Factory-Spalte: IDs bleiben, fremde Spalte steht vor Done.
    vorhanden = [{"id": "n", "name": "Neu", "color": "GRAY"}, {"id": "b", "name": "Bereit", "color": "PURPLE"},
                 {"id": "d", "name": "Done", "color": "GREEN"}]
    m = mutation(vorhanden, phasen, False, "F")
    assert m.index('"Anfrage"') < m.index('"Bereit"') < m.index('"Neu"') < m.index('"Done"'), m
    assert 'id: "b"' in m and 'id: "n"' in m and 'id: "d"' in m, m
    # Zweiter Lauf: alles in Ordnung, keine Mutation.
    fertig = [{"id": "a", "name": "Anfrage", "color": "GRAY"}, {"id": "b", "name": "Bereit", "color": "PURPLE"},
              {"id": "n", "name": "Neu", "color": "GRAY"}, {"id": "d", "name": "Done", "color": "GREEN"}]
    assert mutation(fertig, phasen, False, "F") == ""
    # Titel/Namen mit Anführungszeichen werden escaped.
    assert '\\"' in mutation([], 'A"B:GRAY,Done:GREEN', True, "F")
    print("Selbsttest bestanden.")


if __name__ == "__main__":
    if sys.argv[1:] == ["--selbsttest"]:
        selbsttest()
    else:
        print(mutation(json.loads(os.environ["VORHANDEN"] or "[]"), os.environ["PHASEN"],
                       os.environ["NEU"] == "true", os.environ["STATUS_ID"]))
