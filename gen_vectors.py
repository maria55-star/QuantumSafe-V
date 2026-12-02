"""Genereaza seturile de vectori pentru player din hashlib (model de referinta 1).
Format fisier .hex (un cuvant de 32 biti pe linie, hex):
  linia 0: N = numarul de octeti ai mesajului
  apoi ceil(N/4) cuvinte de mesaj, little endian (octetul 0 in bitii 7..0)
  apoi 8 cuvinte asteptate (primii 32 octeti ai SHAKE256), acelasi impachetare."""
import hashlib
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "data", "vectors")
OUT_BYTES = 32

SETS = {
    "empty":  b"",
    "abc":    b"abc",
    "word4":  bytes([0x00, 0x01, 0x02, 0x03]),
    "msg64":  bytes(range(64)),
    "msg135": bytes((7 * i + 1) % 256 for i in range(135)),
    "msg136": bytes((3 * i + 5) % 256 for i in range(136)),   # exact rate: bloc de padding suplimentar
}


def pack(b: bytes):
    b = b + b"\x00" * (-len(b) % 4)
    return [int.from_bytes(b[i:i + 4], "little") for i in range(0, len(b), 4)]


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, msg in SETS.items():
        exp = hashlib.shake_256(msg).digest(OUT_BYTES)
        words = [len(msg)] + pack(msg) + pack(exp)
        with open(os.path.join(OUT, f"v_{name}.hex"), "w") as f:
            f.write("\n".join(f"{w:08x}" for w in words) + "\n")
        with open(os.path.join(OUT, f"v_{name}.expected.txt"), "w") as f:
            f.write(exp.hex() + "\n")
        print(f"{name}: {len(msg)} octeti -> {exp.hex()[:16]}...")


if __name__ == "__main__":
    main()
