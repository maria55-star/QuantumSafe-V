"""Citeste logurile din logs/player_<simulator>_<set>.log si scrie results/players_m1.csv
(vector set, simulator, pass/fail, log path), cum cere checklist-ul Temei 12."""
import csv
import glob
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def main():
    rows = []
    for log in sorted(glob.glob(os.path.join(ROOT, "logs", "player_*.log"))):
        base = os.path.basename(log)[len("player_"):-len(".log")]
        sim, vset = base.split("_", 1)
        text = open(log, errors="replace").read()
        m = re.search(r"RESULT\s+\S+\s+(\S+)(.*)", text)
        if m:
            verdict, detail = m.group(1), m.group(2).strip()
        elif "not found" in text.lower() or "not recognized" in text.lower():
            verdict, detail = "NOT_RUN", "simulator missing"
        else:
            verdict, detail = "ERROR", "no RESULT line (compile or run error, see log)"
        rows.append([vset, sim, verdict, detail, os.path.relpath(log, ROOT).replace("\\", "/")])
    out = os.path.join(ROOT, "results", "players_m1.csv")
    with open(out, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["vector_set", "simulator", "verdict", "detail", "log_path"])
        w.writerows(rows)
    for r in rows:
        print(",".join(r))
    print(f"-> {os.path.relpath(out, ROOT)} ({len(rows)} randuri)")


if __name__ == "__main__":
    main()
