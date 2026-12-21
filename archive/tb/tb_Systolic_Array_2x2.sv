`timescale 1ns / 1ps

module tb_Systolic_Array_2x2 ();
    
    logic        clk;
    logic        reset;
    logic [ 7:0] SA_a0;
    logic [ 7:0] SA_a1;
    logic [ 7:0] SA_b0;
    logic [ 7:0] SA_b1;
    logic [31:0] SA_acc_out0;
    logic [31:0] SA_acc_out1;
    logic [31:0] SA_acc_out2;
    logic [31:0] SA_acc_out3;
    
    Systolic_Array_2x2 dut (.*);

    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_Systolic_Array_2x2);
        clk = 0;
        reset = 1;
        SA_a0=0; 
        SA_a1=0;
        SA_b0=0;
        SA_b1=0;
        #20;
        reset = 0;
        @(posedge clk);
        SA_a0=1;
        SA_a1=0;
        SA_b0=5;
        SA_b1=0;
        @(posedge clk);
        SA_a0=2;
        SA_a1=3;
        SA_b0=7;
        SA_b1=6;
        @(posedge clk);
        SA_a0=0;
        SA_a1=4;
        SA_b0=0;
        SA_b1=8;
        @(posedge clk);
        #20;
        $display("SA_acc_out0 = %d", SA_acc_out0);
        #1;
        $display("SA_acc_out1= %d", SA_acc_out1);
        #1;
        $display("SA_acc_out2 = %d", SA_acc_out2);
        #1;
        $display("SA_acc_out3 = %d", SA_acc_out3);
        $finish;
    end
endmodule