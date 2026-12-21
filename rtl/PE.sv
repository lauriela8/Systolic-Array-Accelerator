`timescale 1ns / 1ps
`include "MAC.sv"

module PE (
    input  logic        clk,
    input  logic        reset,
    input  logic        clear,
    input  logic [ 7:0] PE_a,
    input  logic [ 7:0] PE_b,
    output logic [ 7:0] PE_a_out,
    output logic [ 7:0] PE_b_out,
    output logic [31:0] PE_acc_out
);

    logic [31:0] MAC_out;
    logic [31:0] acc_reg;

    MAC MAC1 (
        .a(PE_a),
        .b(PE_b),
        .acc_in(acc_reg),
        .acc_out(MAC_out)
    );

    always_ff @(posedge clk) begin
        if (reset) begin
            PE_a_out <= 0;
            PE_b_out <= 0;
        end else if (clear) begin
            acc_reg    <= 0;
            PE_acc_out <= 0;
        end else begin
            PE_a_out <= PE_a;
            PE_b_out <= PE_b;
            acc_reg <= MAC_out;
            PE_acc_out <= acc_reg;
        end
    end

endmodule
