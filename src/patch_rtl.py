"""Copiaza data/rtl in build/rtl si aplica corectura minima de portabilitate (DECISIONS D05):
listele de sensibilitate explicite (fara posedge/negedge) care contin tablouri sunt refuzate
de Icarus 12 ("Array ... needs an array index here"). In fisierele listate mai jos,
aceste liste devin always @*. data/rtl ramane neatins, ca sursa originala."""
import os
import re
import shutil

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "data", "rtl")
DST = os.path.join(ROOT, "build", "rtl")
FILES = ["state_ram.v"]          # fisierele in care Icarus raporteaza erorile
ALWAYS = re.compile(r"always\s*@\s*\(([^()]*)\)", re.S)


def patch(text):
    count = 0

    def repl(m):
        nonlocal count
        if "posedge" in m.group(1) or "negedge" in m.group(1) or m.group(1).strip() == "*":
            return m.group(0)
        count += 1
        return "always @*"
    return ALWAYS.sub(repl, text), count


def main():
    if os.path.isdir(DST):
        shutil.rmtree(DST)
    shutil.copytree(SRC, DST)
    for fname in FILES:
        p = os.path.join(DST, fname)
        text, n = patch(open(p, encoding="utf-8", errors="replace").read())
        open(p, "w", encoding="utf-8").write(text)
        print(f"{fname}: {n} liste de sensibilitate inlocuite cu @*")


if __name__ == "__main__":
    main()
