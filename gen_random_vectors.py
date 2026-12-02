"""Rulare cu seed (rolul C): genereaza mesaje aleatoare reproductibile din --seed.
Acelasi seed da aceleasi mesaje, deci aceleasi rezultate (reproductibilitate)."""
import argparse
import hashlib
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gen_vectors import OUT, OUT_BYTES, pack   # noqa: E402


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed", type=int, default=2026)
    ap.add_argument("--count", type=int, default=4)
    a = ap.parse_args()
    rng = random.Random(a.seed)
    os.makedirs(OUT, exist_ok=True)
    for k in range(a.count):
        n = rng.randint(0, 136)                      # un singur bloc (<= rate)
        msg = bytes(rng.randrange(256) for _ in range(n))
        exp = hashlib.shake_256(msg).digest(OUT_BYTES)
        name = f"v_seed{a.seed}_{k}"
        with open(os.path.join(OUT, name + ".hex"), "w") as f:
            f.write("\n".join(f"{w:08x}" for w in [n] + pack(msg) + pack(exp)) + "\n")
        print(f"{name}: {n} octeti")


if __name__ == "__main__":
    main()
