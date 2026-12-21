`timescale 1ns / 1ps
`include "PE.sv"

module Systolic_Array_2x2 (
    input  logic        clk,
    input  logic        reset,
    input  logic        clear,
    input  logic [ 7:0] SA_a0,
    input  logic [ 7:0] SA_a1,
    input  logic [ 7:0] SA_b0,
    input  logic [ 7:0] SA_b1,
    output logic [31:0] SA_acc_out0,
    output logic [31:0] SA_acc_out1,
    output logic [31:0] SA_acc_out2,
    output logic [31:0] SA_acc_out3
);

    logic [7:0] PE00_a, PE00_b, PE01_a, PE01_b, PE10_a, PE10_b;

    PE PE00 (
        .clk(clk),
        .reset(reset),
        .clear(clear),
        .PE_a(SA_a0),
        .PE_b(SA_b0),
        .PE_a_out(PE00_a),
        .PE_b_out(PE00_b),
        .PE_acc_out(SA_acc_out0)
    );
    PE PE01 (
        .clk(clk),
        .reset(reset),
        .clear(clear),
        .PE_a(PE00_a),
        .PE_b(SA_b1),
        .PE_a_out(PE01_a),
        .PE_b_out(PE01_b),
        .PE_acc_out(SA_acc_out1)
    );
    PE PE10 (
        .clk(clk),
        .reset(reset),
        .clear(clear),
        .PE_a(SA_a1),
        .PE_b(PE00_b),
        .PE_a_out(PE10_a),
        .PE_b_out(PE10_b),
        .PE_acc_out(SA_acc_out2)
    );
    PE PE11 (
        .clk(clk),
        .reset(reset),
        .clear(clear),
        .PE_a(PE10_a),
        .PE_b(PE01_b),
        .PE_a_out(),
        .PE_b_out(),
        .PE_acc_out(SA_acc_out3)
    );
endmodule
