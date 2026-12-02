# Rezumat plan de verificare v1 (o pagina)

IP: SHAKE256 (Keccak) din HQC-KEM, caslab-code/pqc-hqc-hardware. Fisier: plan/plan_v1.vplan.jsonl (18 randuri, VALID - results/plan_validation.txt).

- **Interfata si protocol (R01-R07, R11-R13):** reset, handshake valid/ready la intrare si iesire, stabilitatea iesirii, headerul (mod + lungime), cuvantul de lungime cu eof, ordinea octetilor, numarul de cuvinte livrate, squeeze suplimentar, back-pressure.
- **Corectitudine criptografica (R08-R10, R14):** mesaj gol, mesaje de un bloc de 0..136 octeti, mai multe blocuri, operatii consecutive; referinta: hashlib + implementare independenta (ref/).
- **Intrebari de specificatie (R15):** force_done / force_done_ack.
- **Securitate, idee proprie (S01-S03):** fara iesire inainte de final, stare stearsa intre operatii, stare neexpusa pe dout.

Stare la M1: R07, R08, R09 in lucru (vectorii trec pe Icarus si Verilator, results/players_m1.csv); restul planificate pentru M2.
Ambiguitati gasite in documentatie: DECISIONS D01, D02, D07.
