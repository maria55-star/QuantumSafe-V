"""Compara cele doua referinte (hashlib si implementarea independenta keccak_ref.py)
pe toate seturile de vectori si scrie results/ref_check.csv."""
import csv
import hashlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, "src"))
from keccak_ref import shake256          # noqa: E402
from gen_vectors import SETS, OUT_BYTES  # noqa: E402


def main():
    path = os.path.join(ROOT, "results", "ref_check.csv")
    ok_all = True
    with open(path, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["vector_set", "msg_bytes", "hashlib", "keccak_ref", "agree"])
        for name, msg in SETS.items():
            a = hashlib.shake_256(msg).hexdigest(OUT_BYTES)
            b = shake256(msg, OUT_BYTES).hex()
            ok_all &= (a == b)
            w.writerow([name, len(msg), a, b, "yes" if a == b else "NO"])
            print(f"{name:7s} agree={a == b}")
    print("toate referintele sunt de acord" if ok_all else "DEZACORD intre referinte")
    return 0 if ok_all else 1


if __name__ == "__main__":
    sys.exit(main())
