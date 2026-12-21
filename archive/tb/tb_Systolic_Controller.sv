`timescale 1ns / 1ps
`include "Systolic_Controller.sv"
`include "Systolic_Array_2x2.sv"

module tb_Systolic_Controller ();
    logic clk;
    logic reset; 
    logic start; 
    logic done;
    logic [7:0] SA_a0;
    logic [7:0] SA_a1;
    logic [7:0] SA_b0;
    logic [7:0] SA_b1;
    logic [31:0] SA_acc_out0;
    logic [31:0] SA_acc_out1;
    logic [31:0] SA_acc_out2;
    logic [31:0] SA_acc_out3;

     // 컨트롤러 인스턴스
    Systolic_Controller ctrl (
        .clk(clk), .reset(reset), .start(start),
        .a00(8'd1), .a01(8'd2), .a10(8'd3), .a11(8'd4),
        .b00(8'd5), .b01(8'd6), .b10(8'd7), .b11(8'd8),
        .SA_a0(SA_a0), .SA_a1(SA_a1),
        .SA_b0(SA_b0), .SA_b1(SA_b1),
        .done(done)
    );

    // Systolic Array 인스턴스
    Systolic_Array_2x2 sa (
        .clk(clk), .reset(reset),
        .SA_a0(SA_a0), .SA_a1(SA_a1),
        .SA_b0(SA_b0), .SA_b1(SA_b1),
        .SA_acc_out0(SA_acc_out0), .SA_acc_out1(SA_acc_out1),
        .SA_acc_out2(SA_acc_out2), .SA_acc_out3(SA_acc_out3)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
        clk = 0; reset = 1; start = 0;
        @(posedge clk); #1;
        reset = 0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        repeat(20) @(posedge clk);
        $display("out0=%0d out1=%0d out2=%0d out3=%0d",
            SA_acc_out0, SA_acc_out1, SA_acc_out2, SA_acc_out3);
        $finish;
    end

endmodule