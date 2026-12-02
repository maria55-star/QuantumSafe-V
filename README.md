# QuantumSafe-V - M1 - Tema 12 Close the Loop - SHAKE256 (HQC-KEM)

Echipa qsafe: Maria Buda (A), Diana Cristea (B), Maya Jabri Tabrizi (C)

Repository: https://github.com/maria55-star/QuantumSafe-V

IP verificat: submodulul **SHAKE256 (Keccak)** din HQC-KEM, `caslab-code/pqc-hqc-hardware`,
`hardware/common/shake256`, commit `ef5d5d7032f18b0a1ac5e0269080fecf36955d05` (copie in `data/rtl/`, licenta GPL-3.0 in `data/rtl/LICENSE`).

## Unelte (versiunile cu care s-au obtinut rezultatele din results/)
| Unealta | Versiune |
|---|---|
| Python | 3.13 (merge si cu 3.10+; doar biblioteca standard, vezi requirements.txt) |
| Icarus Verilog | 12.0 |
| Verilator | 5.020 |
| Model de limbaj | nu se foloseste (tema 12 nu cere model) |

Pe Windows: Icarus are installer nativ; Verilator se ruleaza cel mai simplu din WSL (Ubuntu): `sudo apt install iverilog verilator python3`, apoi `./run_all.sh`.

## Rulare (o comanda pe pas)
| Pas | Comanda | Rezultat |
|---|---|---|
| Totul | `./run_all.sh` (Linux/WSL) sau `run_all.bat` (Windows) | rescrie tot `results/` si `logs/` |
| Vectori + set aleator cu seed | `python src/gen_vectors.py` si `python src/gen_random_vectors.py --seed 2026` | `data/vectors/` |
| Referinta independenta | `python ref/shake_ref.py` | `results/ref_check.csv` |
| Teste unitare | `python -m unittest discover -s tests -v` | `results/unit_tests.txt` |
| Validarea planului | `python src/validate_plan.py plan/plan_v1.vplan.jsonl` | `results/plan_validation.txt` |
| Corectura de portabilitate | `python src/patch_rtl.py` | `build/rtl/` (vezi DECISIONS D05) |
| Players | pasul 5 din `run_all` (Icarus + Verilator) | `logs/player_<sim>_<set>.log` |
| Tabelul players | `python src/collect_players.py` | `results/players_m1.csv` |

## Demo: un mesaj adus de recenzent
`./run_demo.sh "mesajul"` (Linux/WSL) sau `run_demo.bat "mesajul"` (Windows). Afiseaza amprenta asteptata din Python, apoi cele 8 cuvinte scoase de circuit si verdictul (PASS/FAIL). Necesita Python si Icarus.

Alt seed: `SEED=7 ./run_all.sh` (Linux) sau `set SEED=7` apoi `run_all.bat` (Windows).

## Structura
- `data/rtl/` sursa originala, neatinsa; `build/rtl/` copia cu corectura minima (generata).
- `tb/player.v` vector player; `src/` scripturi; `ref/` referinta independenta; `tests/` teste.
- `plan/` planul de verificare v1; `mutants/planned.md` mutantii planificati.
- `docs/M1.md` documentul de predare; `DECISIONS.md` deciziile cu dovezi; `ai-log/` jurnalele AI.
