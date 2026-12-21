`timescale 1ns / 1ps
`include "MAC.sv"

module tb_MAC ();
    
    logic        clk;
    logic        reset;
    logic [ 7:0] a;
    logic [ 7:0] b;
    logic [31:0] acc_in;
    logic [31:0] acc_out;
    
    MAC dut (.*);

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        a=0;
        b=0;
        acc_in=0;
        #20;
        reset = 0;
        a = 2;
        b = 3;
        acc_in = 10;
        #20;
        $display("acc_out = %d", acc_out);
        $finish;
    end
endmodule