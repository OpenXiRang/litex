`timescale 1ns/1ps
module wb_bridge_tb;
  logic clk = 0, rst_n = 0;
  always #5 clk <= ~clk;

  logic wb_cyc = 0, wb_stb = 0, wb_we = 0, wb_ack;
  logic [31:0] wb_adr = 0, wb_dat_w = 0, wb_dat_r;
  logic xr_req_valid, xr_req_ready = 1, xr_req_write, xr_rsp_valid = 0;
  logic [31:0] xr_req_addr, xr_req_wdata, xr_rsp_rdata = 0;
  logic [31:0] csr [0:15];

  wb_xirang_bridge dut (.*);

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      xr_rsp_valid <= 0; xr_rsp_rdata <= 0;
      for (int i = 0; i < 16; i++) csr[i] <= 32'd0;
    end else begin
      xr_rsp_valid <= 0;
      if (xr_req_valid && xr_req_ready) begin
        if (xr_req_write) csr[xr_req_addr[5:2]] <= xr_req_wdata;
        xr_rsp_rdata <= csr[xr_req_addr[5:2]];
        xr_rsp_valid <= 1;
      end
    end
  end

  initial begin
    @(negedge clk); rst_n = 1;
    // Wishbone write 0x2026_1208 -> 0x08
    @(negedge clk); wb_cyc = 1; wb_stb = 1; wb_we = 1; wb_adr = 32'h08; wb_dat_w = 32'h2026_1208;
    while (!wb_ack) @(posedge clk);
    @(negedge clk); wb_cyc = 0; wb_stb = 0; wb_we = 0;
    // Wishbone read 0x08
    @(negedge clk); wb_cyc = 1; wb_stb = 1; wb_we = 0; wb_adr = 32'h08;
    while (!wb_ack) @(posedge clk);
    if (wb_dat_r !== 32'h2026_1208) $finish(1);
    $display("PASS litex: Wishbone B4 <-> XiRang bridge 0x%08x verified", wb_dat_r);
    $finish(0);
  end
endmodule
