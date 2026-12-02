import os
import sys
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "ref"))
sys.path.insert(0, os.path.join(ROOT, "src"))
from keccak_ref import shake256          # noqa: E402
from gen_vectors import pack             # noqa: E402

# SHAKE256 pe mesajul gol, primii 32 de octeti (valoare de test publicata, FIPS 202 / NIST)
EMPTY_256 = "46b9dd2b0ba88d13233b3feb743eeb243fcd52ea62b81b82b50c27646ed5762f"


class TestReference(unittest.TestCase):
    def test_empty_known_value(self):
        self.assertEqual(shake256(b"", 32).hex(), EMPTY_256)

    def test_multi_block(self):
        import hashlib
        msg = bytes(range(256)) * 2          # mai mult de un bloc (136 octeti)
        self.assertEqual(shake256(msg, 200), hashlib.shake_256(msg).digest(200))

    def test_pack_little_endian(self):
        self.assertEqual(pack(bytes([0x00, 0x01, 0x02, 0x03])), [0x03020100])


if __name__ == "__main__":
    unittest.main()
