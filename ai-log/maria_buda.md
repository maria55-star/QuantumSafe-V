# AI-use log - Maria Buda

## Instrument și domeniul utilizării

- **Instrument:** Claude, prin interfața web `claude.ai`.
- **Model:** Claude Opus 5.5 (abonament Claude Pro; denumirea indicată de utilizatoare).
- **Alte asistente AI:** nu am folosit alt asistent AI în afară de Claude.
- **Notă privind prompturile:** pentru primele cinci interacțiuni, prima coloană conține promptul reformulat (aceeași cerere, în altă formulare), nu textul integral. Conversația completă există în contul meu claude.ai.

| Prompt / interacțiune documentată în export | Ce am utilizat și unde | Cum am verificat | Ce am modificat, respins sau ce rămâne neconfirmat |
|---|---|---|---|
| „Am un proiect extern la VPSDM; ce idei de proiect îmi propui, cu o direcție de securitate hardware?” | Am folosit discuția pentru orientarea inițială spre o temă de securitate hardware și pentru explorarea direcției SHA-3/Keccak. Această etapă a precedat alegerea temei oficiale. | Am raportat propunerea la domeniul de proiecte și la cerințele comunicate de cadrul didactic, conform istoricului conversației. | Ideea inițială de a proiecta un nucleu Keccak propriu a fost abandonată după primirea listei oficiale de teme; am trecut la selectarea unei teme din lista profesoarei. |
| „Care dintre temele din această listă se apropie de direcția noastră?” (cu `ProjectTopicsAutomation.pdf` atașat) | Am folosit explicațiile pentru a compara temele disponibile și pentru a identifica Tema 12, „Close the Loop”, cu varianta HQC-KEM. | Am consultat lista de teme, plafonul de notare și condiția de echipă de 2–3 membri din documentul primit. | Au fost eliminate din selecție temele 1–11, deoarece nu corespundeau la fel de bine direcției hardware urmărite de echipă. |
| „Profesoara ne-a întrebat ce IP alegem din listă. Ce submodul din HQC-KEM ar trebui să indicăm?” | Am folosit discuția pentru a delimita IP-ul ales: submodulul SHAKE256 din `caslab-code/pqc-hqc-hardware/hardware/common/shake256`, nu întregul HQC-KEM. Alegerea este reflectată în `docs/M1.md` și în decizia D09 din `DECISIONS.md`. | Am verificat existența submodulului în repository-ul indicat și am raportat funcția SHAKE256 la standardul FIPS 202, conform materialelor consemnate în istoricul conversației. | Alegerea submodulului este documentată; în `DECISIONS.md`, D09 rămâne cu încredere medie și necesită confirmarea încadrării de către profesoară. |
| „Cum organizăm lucrul la proiect pentru milestone-ul M1?” | Am folosit asistența pentru structurarea unui prim plan de verificare și a direcției planului de inovație. Artefactele aferente sunt `plan/plan_v1.vplan.jsonl`, `plan/plan_summary.md` și secțiunea 4 din `docs/M1.md`. | Planul a fost raportat la protocolul din `data/rtl/readme.txt`, la interfața RTL și la validatorul `src/validate_plan.py`; rezultatul arhivat este `results/plan_validation.txt` (18 rânduri, VALID). | Planul este o versiune v1 pentru M1, nu o verificare complet implementată. Coverage-ul, scoreboard-ul extins și experimentul comparativ de inovație rămân pentru M2. |
| „Acesta este ghidul de predare pentru M1. Ce trebuie să facem concret ca să-l respectăm?” (cu `Milestone_1_Submission_Guidelines.md` atașat) | Am folosit ghidul și explicațiile pentru a înțelege structura de predare și pentru a organiza scheletul arhivei M1: documentație, plan, referință, vector player, scripturi, rezultate, loguri și jurnale AI. Arhiva rezultată este `M1_T12_qsafe.zip`. | Am confruntat structura cu ghidul M1. Rezultatele păstrate în arhivă includ `results/players_m1.csv` (20/20 PASS pe 10 seturi × 2 simulatoare), `results/ref_check.csv` (6/6 acord între cele două referințe), `results/unit_tests.txt` (3 teste OK) și `results/plan_validation.txt` (VALID). | Materialele generate cu asistență AI au fost tratate ca punct de plecare și trebuie înțelese și apărate de membrii echipei. Exportul disponibil nu permite atribuirea exactă, prompt-cu-prompt, a fiecărui fișier din arhivă. Rezultatele existente nu demonstrează încă acoperirea tuturor scenariilor din plan. |
| Interacțiune identificată în export: întrebarea „unde in cadrul acestor fisiere este de fapt demo ul ?”. | Am folosit răspunsul pentru identificarea fluxului de demo: `run_demo.sh` / `run_demo.bat` și `src/make_vector.py`. | Istoricul conversației consemnează testarea demo-ului cu un mesaj nou și verdict PASS. În arhivă, instrucțiunile sunt în `README.md`, iar scriptul Linux este `run_demo.sh`. | Demo-ul este limitat la un singur bloc; `src/make_vector.py` returnează eroare pentru mesaje mai mari de 136 octeți. |
| Exportul enumeră și întrebări de clarificare despre scopul proiectului, sarcinile până la milestone, formatul ZIP, completarea jurnalelor AI și denumirea proiectului. Nu păstrează textul integral al fiecărui prompt. | Am folosit explicațiile pentru a clarifica scopul proiectului, structura de predare, numele `QuantumSafe-V` și echipa `qsafe`. | Am comparat structura arhivei cu ghidul de predare și am verificat existența fișierelor enumerate în arhivă. | Aceste interacțiuni nu pot fi transformate în citate exacte pe baza exportului-sinteză. Prompturile complete trebuie recuperate din istoricul original Claude dacă se solicită conformitate literală. |
| Claude: revizuirea jurnalelor AI ale echipei înainte de predare. | La revizuire a fost identificată o afirmație prea puternică în D06 și M7: vectorii aliniați la octet (135 și 136 de octeți) nu pot distinge pragul de padding `rate-6` de `rate-5`. Au fost corectate `DECISIONS.md`, `mutants/planned.md`, `docs/M1.md` și întrebarea 7 din jurnalul Mayei. | Am verificat calculul: un mesaj de 1080 sau 1088 de biți declanșează același comportament pentru orice prag între `rate-1` și `rate-8`; pentru M7 e nevoie de un mesaj de 1083 de biți. | Detectarea M7 rămâne pentru M2 (lungimi de mesaj în biți). |

## Reflecție

Am folosit Claude atât pentru clarificarea conceptelor și a cerințelor temei, cât și pentru generarea și structurarea unor materiale inițiale pentru M1. Nu tratez răspunsurile AI ca dovezi de corectitudine: planul a fost verificat prin validator și confruntat cu documentația disponibilă, iar rezultatele de simulare și referințele sunt păstrate separat în `results/` și `logs/`.

În această etapă, proiectul verifică un set limitat de vectori și scenarii. Rezultatul de 20/20 PASS se referă la cele 10 seturi rulate pe Icarus și Verilator; acordul dintre `hashlib` și referința Keccak independentă este documentat pentru cele 6 seturi din `results/ref_check.csv`. Nu consider aceste rezultate echivalente cu acoperirea completă a planului. Pentru M2, echipa trebuie să extindă verificarea la scenariile încă neimplementate și să poată explica independent deciziile tehnice și codul folosit.

**Limitare documentară:** exportul pus la dispoziție este o sinteză a conversației, nu istoricul integral cu toate prompturile. În consecință, acest jurnal descrie fidel interacțiunile identificabile, dar nu pretinde că fragmentele prezentate sunt prompturile complete cerute de ghid.


## Întrebări tehnice pentru aprofundare și pregătirea demo-ului

**Notă:** întrebările de mai jos sunt un material de autoevaluare pregătit pentru a verifica înțelegerea părții A. Ele NU sunt prezentate ca prompturi istorice trimise lui Claude și nu înlocuiesc tabelul interacțiunilor efectiv documentate.

1. **De ce am ales SHAKE256 și ce legătură are cu HQC-KEM?**  
   SHAKE256 este o funcție XOF din familia Keccak, definită în FIPS 202. Spre deosebire de un hash cu lungime fixă, permite solicitarea unui număr de biți/octeti de ieșire ales de utilizator. În proiect nu implementăm întregul HQC-KEM, ci verificăm submodulul SHAKE256 folosit în acel context. Trebuie să putem explica faptul că verificarea unui submodul nu echivalează cu verificarea întregului KEM.

2. **De ce nu am putut interpreta headerul numai după README?**  
   README descrie bitul 31 ca selector SHAKE și biții 30..0 ca lungime. RTL-ul din `control_path.v` folosește însă și bitul 30 pentru alegerea rate-ului SHAKE128/SHAKE256. D01 documentează această discrepanță: bitul 31 = 0 selectează familia SHAKE, bitul 30 = 1 selectează SHAKE256, iar biții 29..0 transportă lungimea. Decizia se bazează pe codul RTL și pe headerul din testbench-ul original, nu pe presupunerea că README este complet.

3. **Cum am stabilit că lungimea cerută este exprimată în biți?**  
   README spune explicit că lungimea este în biți, în timp ce numele variabilei `requested_bytes` din RTL sugerează octeți. În D02 am folosit și un test măsurabil: pentru o cerere de 256, player-ul primește opt cuvinte de 32 de biți. Dacă valoarea ar fi fost interpretată ca 256 octeți, ar fi rezultat 64 de cuvinte. Numele variabilei nu este suficient pentru a contrazice protocolul și comportamentul observat.

4. **Ce înseamnă handshake-ul valid/ready și de ce este important pentru plan?**  
   O tranzacție este acceptată pe frontul crescător când `valid` și `ready` sunt simultan 1. Dacă `valid=1` și `ready=0`, sursa trebuie să păstreze datele stabile până când receptorul le poate accepta. Acest lucru motivează cerințele R02, R03 și R13 pentru intrare, stabilitatea ieșirii și back-pressure.

5. **De ce am inclus resetul, mesajele-limită și operațiile consecutive în plan?**  
   Resetul verifică revenirea DUT-ului într-o stare cunoscută; mesajele de la limita rate-ului verifică padding-ul și tranziția dintre blocuri; operațiile consecutive verifică dacă starea internă a unui mesaj anterior influențează următorul rezultat. Aceste scenarii sunt reprezentate în plan prin R01, R09, R10 și R14. În M1 unele sunt planificate, nu toate executate.

6. **De ce `force_done` rămâne o întrebare deschisă?**  
   Porturile `force_done` și `force_done_ack` există în `keccak_top.v`, dar README nu explică semantica lor, iar testbench-ul original nu conectează `force_done_ack`. Fără o cerință documentată nu putem inventa comportamentul așteptat. De aceea R15 și D07 păstrează întrebarea deschisă, iar player-ul menține `force_done=0`.

7. **Care este diferența dintre planul de verificare și rezultatele M1?**  
   Planul definește ce trebuie verificat, stimulii, observațiile și criteriile de sign-off. Rezultatele M1 demonstrează doar subsetul implementat: vectorii rulați pe două simulatoare și validările documentate. Nu trebuie afirmat că toate cele 18 rânduri sunt deja acoperite; rezumatul planului precizează că mai multe scenarii rămân pentru M2.

8. **Cum justificăm planul de inovație?**  
   Prima direcție urmează tema: stimul ghidat de coverage comparat cu random simplu, pe aceleași limite și seed-uri, măsurând numărul de rulari/cicluri până la atingerea coverage-ului și coverage-ul după un buget fix. A doua direcție propune proprietăți de securitate S01–S03 și compară detectarea mutanților de securitate cu și fără aserțiuni. În M1 acestea sunt planuri de măsurare, nu rezultate experimentale deja obținute.

**Fișiere de revizuit pentru susținerea răspunsurilor:** `plan/plan_summary.md`, `plan/plan_v1.vplan.jsonl`, `DECISIONS.md` (D01, D02, D07, D09), `data/rtl/readme.txt`, `data/rtl/control_path.v`, `docs/M1.md`.
