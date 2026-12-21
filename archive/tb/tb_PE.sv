`timescale 1ns / 1ps
`include "PE.sv"

module tb_PE ();
    
    logic        clk;
    logic        reset;
    logic [ 7:0] PE_a;
    logic [ 7:0] PE_b;
    logic [31:0] PE_acc_in;
    logic [ 7:0] PE_a_out;
    logic [ 7:0] PE_b_out;
    logic [31:0] PE_acc_out;
    
    PE dut (.*);

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        PE_a=0;
        PE_b=0;
        PE_acc_in=0;
        #20;
        reset = 0;
        PE_a = 2;
        @(posedge clk);
        #1;
        $display("PE_a_out = %d", PE_a_out);
        PE_b = 3;
        @(posedge clk);
        #1;
        $display("PE_b_out = %d", PE_b_out);
        PE_acc_in = 10;
        #20;
        $display("PE_acc_out = %d", PE_acc_out);
        $finish;
    end
endmodule