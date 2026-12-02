"""Verifica plan/plan_v1.vplan.jsonl: JSON valid pe fiecare linie, campuri obligatorii,
ID-uri unice, referinta la specificatie prezenta. Daca exista validate.py din pachetul
profesoarei, acela are prioritate (vezi README)."""
import json
import os
import sys

REQUIRED = ["id", "spec_ref", "requirement", "fault_model", "coverage_item",
            "stimulus_knob", "observation_point", "check", "signoff_criterion", "status"]


def main(path):
    errors, ids, n = [], set(), 0
    with open(path, encoding="utf-8") as f:
        for ln, line in enumerate(f, 1):
            if not line.strip():
                continue
            n += 1
            try:
                row = json.loads(line)
            except json.JSONDecodeError as e:
                errors.append(f"line {ln}: invalid JSON ({e})")
                continue
            for k in REQUIRED:
                if not str(row.get(k, "")).strip():
                    errors.append(f"line {ln}: missing field '{k}'")
            if row.get("id") in ids:
                errors.append(f"line {ln}: duplicate id {row.get('id')}")
            ids.add(row.get("id"))
    print(f"rows: {n}")
    print("\n".join(errors) if errors else "VALID")
    return 1 if errors else 0


if __name__ == "__main__":
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    sys.exit(main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(root, "plan", "plan_v1.vplan.jsonl")))
