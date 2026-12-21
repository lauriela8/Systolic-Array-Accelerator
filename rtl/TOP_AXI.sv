`timescale 1ns / 1ps

module TOP_AXI (
    input logic clk,
    input logic reset,
    // AW Channel
    input logic AWVALID,
    output logic AWREADY,
    input logic [31:0] AWADDR,
    // W Channel
    input logic WVALID,
    output logic WREADY,
    input logic [31:0] WDATA,
    // B Channel
    input logic BREADY,
    output logic BVALID,
    output logic [1:0] BRESP,
    // Read Signal
    input logic ARVALID,
    input logic [31:0] ARADDR,
    output logic ARREADY,
    // R Channel
    input logic RREADY,
    output logic [31:0] RDATA,
    output logic RVALID,
    output logic [1:0] RRESP
);

  logic start, done;
  logic [7:0] a00, a01, a10, a11;
  logic [7:0] b00, b01, b10, b11;
  logic [31:0] SA_acc_out0;
  logic [31:0] SA_acc_out1;
  logic [31:0] SA_acc_out2;
  logic [31:0] SA_acc_out3;
  logic [7:0] SA_a0, SA_a1, SA_b0, SA_b1;
  logic clear;

  AC_AXI_W_Slave AXI_W (.*);
  AC_AXI_R_Slave AXI_R (.*);
  Systolic_Controller SC (.*);
  Systolic_Array_2x2 SA_2x2 (.*);

endmodule
