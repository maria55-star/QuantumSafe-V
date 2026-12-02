# Mutanti planificati (M1)

Fiecare mutant e o modificare mica, intr-o copie, a RTL-ului din build/rtl/. Un mutant e "ucis" daca cel putin un test pica.

| ID | Unde | Modificarea | Rand din plan | Testul care ar trebui sa-l prinda |
|---|---|---|---|---|
| M1 | data/rtl/rc.v:40 | o constanta de runda cu un bit inversat | R08, R09 | orice vector (scoreboard) |
| M2 | data/rtl/control_path.v:474 | eof ignorat (`eof_internal = 1'b0`) | R06 | toti vectorii (timeout sau rezultat gresit) |
| M3 | data/rtl/control_path.v:365 | bitul de mod fortat la 0 (rata SHAKE128) | R05 | toti vectorii |
| M4 | data/rtl/control_path.v:1044 | dout_valid activat cu o stare mai devreme | S01 | aserciunea S01 + scoreboard |
| M5 | data/rtl/control_path.v:413 | reset_ram = 1'b0 la un header nou (starea nu se sterge) | S02, R14 | doua hash-uri la rand |
| M6 | data/rtl/control_path.v:1091 | lungimea ramasa scazuta gresit | R11 | numararea cuvintelor (total_words) |
| M7 | data/rtl/control_path.v:482 | pragul extra_pad rate-6 schimbat in rate-5 | R09 (D06) | un mesaj de 1083 de biti (nealiniat la octet). Vectorii actuali msg135/msg136 NU il pot prinde: sunt aliniati la octet si se comporta la fel pentru orice prag intre rate-1 si rate-8. Player-ul trebuie extins pentru lungimi in biti (M2) |

Pana la M2: script `src/run_mutants.py` care aplica fiecare mutant in build/, ruleaza toti vectorii cu seed si scrie `results/kill_matrix.csv`.
