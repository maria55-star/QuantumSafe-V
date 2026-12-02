# AI-use log - Maya Jabri Tabrizi

## Instrument și tipul utilizării

- **Utilizare AI directă:** materialele din arhivă nu au fost generate din prompturile mele. Singura utilizare directă a fost Claude (claude.ai, Claude Opus 5.5), pentru revizuirea acestui jurnal, instalarea uneltelor și pregătirea demo-ului. Nu am folosit alt asistent AI. Toate prompturile sunt în tabelul de mai jos.
- **Utilizare indirectă:** am primit de la Maria Buda arhiva de echipă care conținea materiale realizate cu asistență AI în conversația ei cu Claude (`claude.ai`).
- **Model Claude:** Claude Opus 5.5, folosit direct de mine (vezi „Prompturi directe”). Interacțiunile Mariei au fost realizate tot cu Claude Opus 5.5, prin Claude Pro.

| Data | Unealta / proveniența | Prompturi introduse de mine | Materiale AI-assisted primite și utilizarea lor | Cum am verificat | Ce am modificat, respins sau ce rămâne de clarificat |
|---|---|---|---|---|---|
| 2026-12-02 | Materiale generate cu asistență Claude în conversația Mariei Buda; primite indirect în arhiva echipei. | Nu am introdus prompturi direct; prin urmare, nu există prompt propriu de raportat. | Am revizuit partea atribuită rolului C: `mutants/planned.md`, care enumeră șapte mutanți planificați și legătura lor cu rânduri din plan, precum și `src/gen_random_vectors.py`, care generează vectori reproductibili folosind parametrul `--seed`. Scriptul este apelat și din `run_all.sh`. | Am consultat `mutants/planned.md`, `src/gen_random_vectors.py`, integrarea din `run_all.sh` și fișierele `data/vectors/v_seed2026_*.hex` împreună cu rezultatele lor din `results/players_m1.csv`. Pentru seed-ul 2026 sunt păstrate patru seturi, fiecare rulat pe Icarus și Verilator. | Nu am formulat modificări sau respingeri în conversația AI, deoarece nu am interacționat direct cu asistentul. Mutanții sunt planificați, nu injectați și executați automat în M1; scriptul `run_mutants.py` și kill matrix sunt prevăzute pentru M2. |

## Prompturi directe

Notă: coloana „Interacțiune” conține un rezumat al cererilor mele, nu textul integral al prompturilor. Conversația completă există în contul meu claude.ai.

| Data | Unealta si versiunea | Interacțiune (rezumat, nu text integral) | Ce am folosit si unde | Cum am verificat | Ce am modificat sau respins |
|---|---|---|---|---|---|
| 2026-12-03 | Claude, claude.ai, Claude Opus 5.5 | Am cerut o revizuire a jurnalelor AI ale echipei față de cerințele M1 (atașând arhiva, ghidul M1 și lista temelor). | Corectarea acestui jurnal: am adăugat interacțiunile directe cu AI. | Am comparat observațiile cu cerințele din lista temelor; partea de Python a fost rulată din nou pe o copie curată, cu aceleași rezultate. | Am păstrat corecturile propuse pentru jurnal. |
| 2026-12-03 | Claude, claude.ai, Claude Opus 5.5 | Am cerut ajutor la instalarea Python și Icarus Verilog pe laptop, pentru demo. | Python 3.14.10 (cu PATH) și Icarus Verilog v12, aceeași versiune cu care au fost obținute rezultatele din arhivă. | Am rulat pe laptopul meu: `run_demo.bat "test"` -> `RESULT demo PASS`; `python src\gen_random_vectors.py --seed 2026` -> 4 mesaje de 30, 6, 127, 135 octeți, identice cu `data/vectors/v_seed2026_*.hex`; `python ref\shake_ref.py` -> referințe de acord; testele unitare -> 3 OK; player-ul pe `v_abc` -> PASS. | Am ales Icarus v12 în locul v14, ca să rămân pe versiunea testată. Nu am rulat `run_all.bat` (fără Verilator ar fi rescris `results/`). |
| 2026-12-03 | Claude, claude.ai, Claude Opus 5.5 | Am cerut pregătirea părții mele de demo (minutul 4: mutanți și rularea cu seed). | Textul de prezentare pentru `mutants/planned.md` și întrebările probabile, pe care le-am folosit ca să repet. | Am verificat că liniile din `mutants/planned.md` (rc.v:40; control_path.v:365, 413, 474, 482, 1044, 1091) corespund modificărilor descrise. | Am reformulat răspunsurile în cuvintele mele pentru demo. |

## Reflecție

Nu am folosit Claude direct pentru a genera materialele din arhivă. Am folosit Claude pentru revizuirea acestui jurnal, instalarea uneltelor și pregătirea demo-ului (vezi „Prompturi directe”). Am primit de la Maria arhiva de echipă, care conținea materiale realizate cu asistență AI, și am revizuit partea asociată rolului meu. Am urmărit în special legătura dintre mutanții planificați și cerințele din plan, precum și reproductibilitatea vectorilor generați cu seed.

`src/gen_random_vectors.py` folosește un generator pseudoaleator inițializat cu valoarea seed-ului; pentru aceeași valoare și aceleași argumente, generează aceleași intrări. Arhiva conține patru vectori pentru seed-ul 2026, iar `results/players_m1.csv` păstrează rezultatele rulării lor pe ambele simulatoare.

Este important să disting între mutanți planificați și mutanți efectiv testați: `mutants/planned.md` descrie șapte modificări care ar trebui injectate, dar automatizarea execuției și kill matrix nu sunt încă implementate în M1. Acestea sunt activități prevăzute pentru M2.

**Notă de transparență:** faptul că nu am introdus prompturi direct nu înseamnă că toate materialele din partea mea au fost scrise fără AI. Materialele primite aveau proveniență AI-assisted prin conversația Mariei; responsabilitatea mea este să le înțeleg, să le verific și să declar distinct orice modificare proprie.


## Întrebări tehnice pentru aprofundare și pregătirea demo-ului

**Notă:** întrebările de mai jos sunt un material de autoevaluare pregătit pentru verificarea înțelegerii părții C. Ele NU sunt prompturi istorice introduse de mine în Claude; utilizarea mea AI a fost indirectă, prin materialele primite de la Maria.

1. **Ce înseamnă reproductibilitatea unui test cu seed?**  
   Generatorul folosește `random.Random(seed)`. Pentru aceeași valoare a seed-ului și aceleași argumente, secvența pseudoaleatoare este aceeași, deci sunt generate aceleași mesaje. Acest lucru permite repetarea unei simulări și investigarea unui rezultat fără a pierde exact intrarea care l-a produs.

2. **Cum sunt generați vectorii aleatori în proiect?**  
   `src/gen_random_vectors.py` acceptă `--seed` și `--count`, inițializează generatorul pseudoaleator și creează mesaje cu lungimi între 0 și 136 de octeți. Pentru fiecare mesaj calculează ieșirea așteptată cu `hashlib.shake_256`, apoi scrie intrarea și cuvintele de ieșire în formatul hex utilizat de player. În M1 au fost generate patru vectori cu seed 2026.

3. **De ce este important să păstrăm seed-ul în rezultate?**  
   Un verdict FAIL fără intrarea reproductibilă este greu de investigat. Seed-ul permite regenerarea exactă a mesajelor și repetarea rulării pe Icarus și Verilator, pentru a vedea dacă problema este în DUT, testbench sau simulator.

4. **Ce este un mutant în verificarea hardware?**  
   Un mutant este o modificare intenționată și controlată a RTL-ului, introdusă pentru a simula un defect. Un mutant este „ucis” dacă testele detectează modificarea printr-un rezultat diferit, o eroare sau un timeout. Scopul nu este să demonstrăm că RTL-ul original trece, ci și că mediul de verificare poate detecta anumite defecte.

5. **Cum se leagă cei șapte mutanți de planul de verificare?**  
   Fiecare mutant din `mutants/planned.md` este asociat cu unul sau mai multe rânduri din plan. De exemplu, M2 ignoră `eof` și este legat de R06; M3 forțează modul SHAKE128 și este legat de R05; M6 modifică decrementarea lungimii și este legat de R11; M4 și M5 vizează proprietăți de securitate S01 și S02. Asocierea arată ce cerință ar trebui să detecteze fiecare defect.

6. **De ce nu putem spune că mutanții au fost deja testați și uciși?**  
   `mutants/planned.md` conține modificările propuse și testele care ar trebui să le detecteze, dar în M1 nu există încă un script care să aplice automat fiecare mutant, să ruleze regresia și să genereze `kill_matrix.csv`. Acesta este un livrabil planificat pentru M2. Prin urmare, în M1 vorbim despre mutanți planificați, nu despre o campanie de mutation testing executată.

7. **Ce verifică M7 și de ce sunt importante mesajele de 135 și 136 octeți?**  
   M7 schimbă pragul `extra_pad` de la `rate-6` la `rate-5`. Mesajele de 135 și 136 octeți sunt cazuri de limită în jurul rate-ului SHAKE256 de 1088 de biți (136 octeți). Ele verifică padding-ul la limita blocului, dar nu pot detecta M7: fiind aliniate la octet, se comportă la fel pentru orice prag între `rate-1` și `rate-8`. Pentru M7 e nevoie de un mesaj de 1083 de biți (nealiniat la octet), planificat pentru M2. D06 justifică pragul `rate-6` prin FIPS 202 (sufixul SHAKE de 4 biți + padding-ul de minim 2 biți).

8. **Ce înseamnă reset activ pe 1 și cum îl aplică player-ul?**  
   În RTL, resetul este activ când `rst=1`, chiar dacă unele laboratoare folosesc convenția `rst_n` activă pe 0. `tb/player.v` pornește cu `rst=1`, îl menține patru fronturi crescătoare și apoi îl dezactivează. D04 documentează polaritatea și durata folosită.

9. **Cum se leagă partea C de planul de inovație?**  
   Generarea cu seed oferă intrări reproductibile pentru compararea strategiilor de stimul. În M2, scriptul de mutation testing ar trebui să ruleze aceeași suită pe fiecare mutant și să producă o matrice kill/pass. Aceasta poate măsura cât de bine detectează testele defectele injectate. În M1 există planificarea mutanților și generatorul cu seed, nu încă rezultatele unei campanii automate.

**Fișiere de revizuit pentru susținerea răspunsurilor:** `src/gen_random_vectors.py`, `mutants/planned.md`, `run_all.sh`, `data/vectors/v_seed2026_*.hex`, `results/players_m1.csv`, `DECISIONS.md` (D04, D06, D09).
