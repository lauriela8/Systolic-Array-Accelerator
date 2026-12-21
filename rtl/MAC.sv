`timescale 1ns / 1ps

module MAC (
    input  logic [ 7:0] a,
    input  logic [ 7:0] b,
    input  logic [31:0] acc_in,
    output logic [31:0] acc_out
);

    logic [15:0] cob;
    // acc_out = acc_in + (a x b)
    always_comb begin
        cob = a * b;
        acc_out = acc_in + 32'(cob);
    end
endmodule

