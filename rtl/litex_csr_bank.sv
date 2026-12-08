`timescale 1ns/1ps
module litex_csr_bank (
  input  logic        clk,
  input  logic        rst_n,
  input  logic        csr_we,
  input  logic [3:0]  csr_adr,
  input  logic [31:0] csr_dat_w,
  output logic [31:0] csr_dat_r
);
  logic [31:0] bank [0:15];
  assign csr_dat_r = bank[csr_adr];
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) for (int i = 0; i < 16; i++) bank[i] <= 32'd0;
    else if (csr_we) bank[csr_adr] <= csr_dat_w;
  end
endmodule
