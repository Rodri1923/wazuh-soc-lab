#!/usr/bin/env python3
"""Validacion estatica de rules/ot_rules.xml, sin necesitar Wazuh.

Chequea: XML bien formado, IDs unicos dentro del rango reservado, if_sid/if_matched_sid
que apuntan a reglas existentes, y simula las condiciones simples (campo + lista) contra
tests/samples/scada_audit.jsonl. NO reemplaza a wazuh-logtest: no evalua frequency/timeframe.
"""
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ID_MIN, ID_MAX = 100200, 100299


def load_rules():
    text = (ROOT / "rules/ot_rules.xml").read_text(encoding="utf-8")
    root = ET.fromstring(f"<root>{text}</root>")  # el archivo tiene varios <group> posibles
    return list(root.iter("rule"))


def load_list():
    hosts = set()
    for line in (ROOT / "rules/lists/ot_authorized_hosts").read_text().splitlines():
        if line.strip():
            hosts.add(line.split(":")[0].strip())
    return hosts


def structural_checks(rules):
    errors, ids = [], set()
    for r in rules:
        rid = int(r.get("id"))
        if not ID_MIN <= rid <= ID_MAX:
            errors.append(f"regla {rid} fuera del rango {ID_MIN}-{ID_MAX}")
        if rid in ids:
            errors.append(f"id duplicado {rid}")
        ids.add(rid)
        if r.find("description") is None:
            errors.append(f"regla {rid} sin description")
    for r in rules:
        for tag in ("if_sid", "if_matched_sid"):
            for el in r.findall(tag):
                ref = int(el.text)
                if ref not in ids:
                    errors.append(f"regla {r.get('id')}: {tag} {ref} no existe")
    return errors


def matches(rule, event, fired, hosts):
    """Evalua if_sid, <field> y <list> (not_match_key). Ignora frequency."""
    if rule.get("frequency"):
        return False
    for el in rule.findall("if_sid"):
        if int(el.text) not in fired:
            return False
    for f in rule.findall("field"):
        if not re.search(f.text, str(event.get(f.get("name"), ""))):
            return False
    for lst in rule.findall("list"):
        in_list = str(event.get(lst.get("field"))) in hosts
        if lst.get("lookup") == "not_match_key" and in_list:
            return False
        if lst.get("lookup") == "match_key" and not in_list:
            return False
    if rule.find("decoded_as") is None and not rule.findall("if_sid"):
        return False
    return True


def simulate(rules, hosts):
    errors = []
    lines = (ROOT / "tests/samples/scada_audit.jsonl").read_text().splitlines()
    for line in filter(str.strip, lines):
        event = json.loads(line)
        fired, consumed = set(), set()
        for r in sorted(rules, key=lambda x: int(x.get("id"))):
            # Wazuh evalua solo la primera regla hermana (mismo if_sid) que matchea
            parent = tuple(sorted(int(e.text) for e in r.findall("if_sid")))
            if parent and parent in consumed:
                continue
            if matches(r, event, fired, hosts):
                fired.add(int(r.get("id")))
                if parent:
                    consumed.add(parent)
        if fired != set(event["expect"]):
            errors.append(f"{event['case']}: esperado {sorted(event['expect'])}, salio {sorted(fired)}")
    return errors


def main():
    rules, hosts = load_rules(), load_list()
    errors = structural_checks(rules) + simulate(rules, hosts)
    for e in errors:
        print("FAIL:", e)
    print("OK" if not errors else f"{len(errors)} errores")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
