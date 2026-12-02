# AI-use log - Diana Cristea

## Instrument și tipul utilizării

- **Utilizare AI directă:** nu am introdus prompturi proprii în Claude pentru materialele din arhivă. Am folosit ChatGPT (plan Go, GPT-6) pentru aprofundarea conceptelor și pentru pregătirea întrebărilor de autoevaluare de la finalul jurnalului.
- **Utilizare indirectă:** am primit de la Maria Buda arhiva de echipă care conținea materiale realizate cu asistență AI în conversația ei cu Claude (`claude.ai`).
- **Model Claude:** nu este aplicabil ca model folosit direct de mine. Maria a indicat că interacțiunile sale au fost realizate cu Claude Opus 5.5, prin Claude Pro.
- **Data primirii/revizuirii consemnată în jurnalul inițial:** 2026-12-02.

| Data | Unealta / proveniența | Prompturi introduse de mine | Materiale AI-assisted primite și utilizarea lor | Cum am verificat | Ce am modificat, respins sau ce rămâne de clarificat |
|---|---|---|---|---|---|
| 2026-12-02 | Materiale generate cu asistență Claude în conversația Mariei Buda; primite indirect în arhiva echipei. | Nu am introdus prompturi direct; prin urmare, nu există prompt propriu de raportat. | Am revizuit componenta atribuită rolului B, în special `tb/player.v`, precum și rezultatele aferente din `results/players_m1.csv`. În documentația M1, partea B include și referința independentă `ref/keccak_ref.py` și analiza ordinii octeților (D03), a corecturii de portabilitate pentru Icarus (D05) și a verificării referinței (D08). | Am consultat codul `tb/player.v`, rezultatele pe ambele simulatoare din `results/players_m1.csv`, logurile corespunzătoare din `logs/` și comparația celor două referințe din `results/ref_check.csv`. Rezultatul arhivat indică 20/20 PASS pentru 10 seturi × 2 simulatoare; `ref_check.csv` indică acord pentru 6 seturi. | Nu am formulat modificări sau respingeri în conversația AI, deoarece nu am interacționat direct cu asistentul. Orice modificare făcută ulterior de mine asupra codului trebuie consemnată separat, cu fișierul și schimbarea concretă. |

## Reflecție

Nu am folosit Claude direct pentru materialele din arhivă; am folosit ChatGPT (plan Go, GPT-6) doar pentru aprofundare. Am primit de la Maria arhiva de echipă, care conținea materiale realizate cu asistență AI, și am revizuit partea asociată rolului meu. Am urmărit în special modul în care `tb/player.v` transmite vectorii către DUT și compară cuvintele de ieșire, precum și rezultatele salvate pentru Icarus și Verilator.

Am separat verificarea RTL de verificarea modelului de referință: rezultatele `players_m1.csv` arată comportamentul player-ului pe seturile testate, iar `ref_check.csv` arată acordul dintre `hashlib` și implementarea Keccak independentă pentru cele șase seturi incluse acolo. Aceste rezultate nu înseamnă că toate scenariile planului sunt deja implementate. Pentru M2 trebuie continuată verificarea scenariilor multi-block, squeeze suplimentar și back-pressure.

**Notă de transparență:** faptul că nu am introdus prompturi direct nu înseamnă că toate materialele din partea mea au fost scrise fără AI. Materialele primite aveau proveniență AI-assisted prin conversația Mariei; responsabilitatea mea este să le înțeleg, să le verific și să declar distinct orice modificare proprie.


## Întrebări tehnice pentru aprofundare și pregătirea demo-ului

**Notă:** întrebările de mai jos sunt un material de autoevaluare pregătit pentru verificarea înțelegerii părții B. Ele NU sunt prompturi istorice introduse de mine în Claude; utilizarea mea AI a fost indirectă, prin materialele primite de la Maria.

1. **Ce face vector player-ul și de ce este necesar?**  
   `tb/player.v` citește un vector de intrare și ieșirea așteptată, trimite cuvintele către DUT respectând protocolul din interfață, colectează cuvintele de ieșire și le compară cu valorile așteptate. Astfel, testbench-ul nu se limitează la a porni circuitul, ci produce un verdict automat PASS/FAIL pentru fiecare set de vectori.

2. **Cum se realizează transferul la intrare?**  
   Task-ul `send_word` pune datele și activează `din_valid` la un front descrescător, apoi așteaptă un front crescător la care `din_ready` este 1. După acceptare, dezactivează `din_valid` la următorul front descrescător. În acest fel, cuvântul este considerat transferat numai când `din_valid && din_ready` sunt simultan 1 la frontul activ.

3. **Cum colectează player-ul datele de ieșire?**  
   Blocul `always @(posedge clk)` urmărește condiția `dout_valid && dout_ready`. La fiecare transfer acceptat incrementează `ntotal`, iar primele opt cuvinte sunt salvate în `got[]` pentru comparație. `dout_ready` este activat după transmiterea intrării, astfel încât player-ul începe să consume rezultatul.

4. **De ce comparăm `raw`, `byteswap` și `bitrev_per_byte`?**  
   Reprezentarea octeților între RTL și referința software poate fi interpretată în ordini diferite. Player-ul testează trei ipoteze: cuvântul exact așa cum a fost primit, inversarea ordinii octeților în cuvânt și inversarea biților în fiecare octet. În rezultatele arhivate, varianta `raw` se potrivește pentru toate seturile testate; această concluzie este consemnată în D03.

5. **De ce sunt opt cuvinte de ieșire?**  
   Player-ul cere 256 de biți (`OUT_BITS=256`). Interfața de ieșire are 32 de biți, deci 256/32 = 8 cuvinte. `ngot` urmărește cele opt cuvinte comparate, iar `ntotal` numără toate transferurile de ieșire observate. Rezultatele M1 arată opt cuvinte livrate pentru cererea respectivă.

6. **Ce demonstrează referința independentă și ce nu demonstrează?**  
   `ref/keccak_ref.py` este o implementare Python separată, iar `hashlib.shake_256` oferă o a doua cale de calcul. `results/ref_check.csv` consemnează acordul pe șase seturi. Acest lucru reduce riscul ca referința folosită să conțină o eroare, dar nu înseamnă că toate cele zece seturi din testele RTL au fost comparate prin ambele referințe. Testele unitare verifică suplimentar mesajul gol, un mesaj multi-block și împachetarea little-endian.

7. **De ce a fost necesară corectura pentru Icarus și de ce nu am editat sursa originală?**  
   Compilarea originală eșua în `state_ram.v` din cauza listelor explicite de sensibilitate care includ tablouri, pe care Icarus 12 nu le acceptă în forma respectivă. `src/patch_rtl.py` produce o copie de build în care cele patru liste sunt înlocuite cu `always @*`. Păstrarea `data/rtl/` neatinsă permite compararea cu sursa primită și face modificarea reproductibilă. D05 are încredere medie și documentează această alegere.

8. **Ce înseamnă 20/20 PASS?**  
   Sunt zece seturi de vectori rulate pe două simulatoare: Icarus 12.0 și Verilator 5.020. PASS înseamnă că player-ul a obținut ieșirea așteptată pentru acele seturi și configurații. Nu înseamnă că toate lungimile, toate protocoalele de back-pressure sau toate scenariile multi-block au fost deja testate.

9. **Ce limitări are player-ul M1?**  
   Player-ul compară opt cuvinte pentru o cerere de 256 de biți și testele M1 sunt orientate către mesaje de cel mult un bloc. Planul include și mai multe blocuri, squeeze suplimentar și back-pressure, dar acestea sunt menționate ca activități încă neimplementate pentru M2. De asemenea, verificarea numărului total de cuvinte livrate poate fi întărită printr-o condiție explicită `ntotal == OUT_WORDS`.

**Fișiere de revizuit pentru susținerea răspunsurilor:** `tb/player.v`, `ref/keccak_ref.py`, `ref/shake_ref.py`, `results/players_m1.csv`, `results/ref_check.csv`, `results/unit_tests.txt`, `DECISIONS.md` (D03, D05, D08).
