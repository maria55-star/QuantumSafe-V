// Vector player v0 pentru keccak_top (SHAKE256), Tema 12, M1.
// Citeste un set de vectori (+VEC=cale) generat de src/gen_vectors.py, il trimite DUT-ului
// dupa protocolul din data/rtl/readme.txt si control_path.v, citeste 8 cuvinte de iesire
// si le compara cu valorile asteptate. Scrie in log o linie "RESULT <set> <verdict> ...".
// Header: bit31 = 0 (SHAKE), bit30 = 1 (SHAKE256, vezi DECISIONS D01), biti 29..0 = lungimea ceruta.
// Lungimea ceruta e trimisa in biti (OUT_BITS = 256), conform readme (vezi D02, de confirmat).
`timescale 1ns/1ps
`include "clog2.v"
`include "keccak_pkg.v"

module player;
  localparam OUT_BITS = 256;
  localparam OUT_WORDS = 8;
  localparam TIMEOUT_NS = 200000;

  reg clk = 1'b0;
  always #5 clk = ~clk;

  reg         rst = 1'b1;
  reg         din_valid = 1'b0;
  reg  [31:0] din = 32'h0;
  wire        din_ready;
  wire        dout_valid;
  reg         dout_ready = 1'b0;
  wire [31:0] dout;
  reg         force_done = 1'b0;
  wire        force_done_ack;

  keccak_top dut (
    .clk(clk), .rst(rst),
    .din_valid(din_valid), .din_ready(din_ready), .din(din),
    .dout_valid(dout_valid), .dout_ready(dout_ready), .dout(dout),
    .force_done(force_done), .force_done_ack(force_done_ack)
  );

  reg [31:0] vec [0:127];  // fisierul are mai putine cuvinte: avertismentul $readmemh e asteptat
  reg [31:0] got [0:OUT_WORDS-1];
  reg [31:0] expw;
  reg [1023:0] vecfile;
  reg [255:0]  setname;
  integer ngot = 0;
  integer ntotal = 0;
  integer nbytes, nwords, i, ok_raw, ok_bswap, ok_brev, done, accepted;

  function [31:0] bswap(input [31:0] w);
    bswap = {w[7:0], w[15:8], w[23:16], w[31:24]};
  endfunction

  function [31:0] brev_bytes(input [31:0] w);
    integer k;
    begin
      for (k = 0; k < 32; k = k + 1)
        brev_bytes[k] = w[(k / 8) * 8 + (7 - (k % 8))];
    end
  endfunction

  task send_word(input [31:0] w);
    begin
      @(negedge clk);
      din       = w;
      din_valid = 1'b1;
      accepted  = 0;
      while (accepted == 0) begin
        @(posedge clk);
        if (din_ready) accepted = 1;
      end
      @(negedge clk);
      din_valid = 1'b0;
    end
  endtask

  // colectarea iesirii: un cuvant la fiecare front cu dout_valid & dout_ready
  always @(posedge clk) begin
    if (dout_valid && dout_ready) begin
      ntotal <= ntotal + 1;
      if (ngot < OUT_WORDS) begin
        got[ngot] <= dout;
        ngot      <= ngot + 1;
      end
    end
  end

  initial begin
    done = 0;
    if (!$value$plusargs("VEC=%s", vecfile)) begin
      $display("RESULT none ERROR missing +VEC=");
      $finish;
    end
    if (!$value$plusargs("NAME=%s", setname)) setname = "unnamed";
    $readmemh(vecfile, vec);
    nbytes = vec[0];
    nwords = (nbytes + 3) / 4;

    repeat (4) @(posedge clk);      // reset activ pe 1 (vezi D04), minim 2 cicluri
    @(negedge clk) rst = 1'b0;
    repeat (2) @(posedge clk);

    send_word({1'b0, 1'b1, 30'd0} | OUT_BITS);          // header
    send_word({1'b1, 31'd0} | (nbytes * 8));            // eof + lungimea blocului in biti
    for (i = 0; i < nwords; i = i + 1) send_word(vec[1 + i]);

    @(negedge clk) dout_ready = 1'b1;
    wait (ngot == OUT_WORDS);
    @(negedge clk);

    ok_raw = 1; ok_bswap = 1; ok_brev = 1;
    for (i = 0; i < OUT_WORDS; i = i + 1) begin
      expw = vec[1 + nwords + i];
      if (got[i] !== expw)             ok_raw = 0;
      if (bswap(got[i]) !== expw)      ok_bswap = 0;
      if (brev_bytes(got[i]) !== expw) ok_brev = 0;
      $display("word %0d got=%08h expected=%08h", i, got[i], expw);
    end
    repeat (3000) @(posedge clk);   // golim iesirea ca sa numaram cate cuvinte livreaza (R11, D02)
    if (ok_raw)        $display("RESULT %0s PASS order=raw total_words=%0d", setname, ntotal);
    else if (ok_bswap) $display("RESULT %0s PASS order=byteswap total_words=%0d", setname, ntotal);
    else if (ok_brev)  $display("RESULT %0s PASS order=bitrev_per_byte total_words=%0d", setname, ntotal);
    else               $display("RESULT %0s FAIL total_words=%0d", setname, ntotal);
    done = 1;
    $finish;
  end

  initial begin
    #(TIMEOUT_NS);
    if (!done) $display("RESULT %0s TIMEOUT words_received=%0d", setname, ngot);
    $finish;
  end
endmodule
