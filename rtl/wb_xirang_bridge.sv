`timescale 1ns/1ps
module wb_xirang_bridge #(
  parameter int AW = 32,
  parameter int DW = 32
)(
  input  logic          clk,
  input  logic          rst_n,
  input  logic          wb_cyc,
  input  logic          wb_stb,
  input  logic          wb_we,
  input  logic [AW-1:0] wb_adr,
  input  logic [DW-1:0] wb_dat_w,
  output logic [DW-1:0] wb_dat_r,
  output logic          wb_ack,
  // XiRang RegManager-compatible downstream
  output logic          xr_req_valid,
  input  logic          xr_req_ready,
  output logic          xr_req_write,
  output logic [AW-1:0] xr_req_addr,
  output logic [DW-1:0] xr_req_wdata,
  input  logic          xr_rsp_valid,
  input  logic [DW-1:0] xr_rsp_rdata
);
  typedef enum logic [1:0] { S_IDLE, S_REQ, S_RSP } st_t;
  st_t st;
  logic wr_r;
  logic [AW-1:0] adr_r;
  logic [DW-1:0] dat_r;

  assign xr_req_valid = (st == S_REQ);
  assign xr_req_write = wr_r;
  assign xr_req_addr  = adr_r;
  assign xr_req_wdata = dat_r;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      st <= S_IDLE;
      wb_ack <= 1'b0;
      wb_dat_r <= '0;
      wr_r <= 1'b0;
      adr_r <= '0;
      dat_r <= '0;
    end else begin
      wb_ack <= 1'b0;
      case (st)
        S_IDLE: if (wb_cyc && wb_stb && !wb_ack) begin
          wr_r <= wb_we;
          adr_r <= wb_adr;
          dat_r <= wb_dat_w;
          st <= S_REQ;
        end
        S_REQ: if (xr_req_ready) st <= S_RSP;
        S_RSP: if (xr_rsp_valid) begin
          wb_dat_r <= xr_rsp_rdata;
          wb_ack <= 1'b1;
          st <= S_IDLE;
        end
        default: st <= S_IDLE;
      endcase
    end
  end
endmodule
