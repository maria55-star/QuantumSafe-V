"""Demo: face un vector dintr-un mesaj adus de recenzent.
  python src/make_vector.py --text "mesajul tau"        (text)
  python src/make_vector.py --hex 00010203              (octeti in hex)
Scrie data/vectors/v_demo.hex si afiseaza amprenta asteptata."""
import argparse
import hashlib
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen_vectors import OUT, OUT_BYTES, pack   # noqa: E402


def main():
    ap = argparse.ArgumentParser()
    g = ap.add_mutually_exclusive_group(required=True)
    g.add_argument("--text")
    g.add_argument("--hex")
    ap.add_argument("--name", default="demo")
    a = ap.parse_args()
    msg = a.text.encode("utf-8") if a.text is not None else bytes.fromhex(a.hex)
    if len(msg) > 136:
        print("Mesajul are peste 136 de octeti (un bloc). Player-ul v0 suporta un singur bloc.")
        return 1
    exp = hashlib.shake_256(msg).digest(OUT_BYTES)
    path = os.path.join(OUT, f"v_{a.name}.hex")
    with open(path, "w") as f:
        f.write("\n".join(f"{w:08x}" for w in [len(msg)] + pack(msg) + pack(exp)) + "\n")
    print(f"mesaj: {len(msg)} octeti")
    print(f"amprenta asteptata (Python): {exp.hex()}")
    print(f"vector scris in {os.path.relpath(path, os.path.dirname(OUT))}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
