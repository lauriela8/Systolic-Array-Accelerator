`timescale 1ns / 1ps

module tb_AXI ();
    logic clk;
    logic reset;
    logic AWVALID;
    logic AWREADY;
    logic [31:0] AWADDR;
    logic WVALID;
    logic WREADY;
    logic [31:0] WDATA;
    logic BREADY;
    logic BVALID;
    logic [1:0] BRESP;
    logic ARVALID;
    logic [31:0] ARADDR;
    logic ARREADY;
    logic RREADY;
    logic [31:0] RDATA;
    logic RVALID;
    logic [1:0] RRESP;
    logic [31:0] done_val, result0_val, result1_val, result2_val, result3_val;

    TOP_AXI dut (.*);

    int error_count = 0;

    logic [31:0] matrix_a, matrix_b;
    logic [31:0] expected0, expected1, expected2, expected3;

    task automatic axi_write(input logic [31:0] addr, input logic [31:0] data);
        @(negedge clk);
        AWVALID = 1;
        AWADDR  = addr;
        WVALID  = 1;
        WDATA   = data;
        @(posedge clk);
        while (AWREADY == 0 || WREADY == 0) begin
            @(posedge clk);
        end
        @(negedge clk);
        AWVALID = 0;
        WVALID  = 0;
        BREADY  = 1;
        wait (BVALID);
        @(posedge clk);  // handshake 성립
        @(negedge clk);
        BREADY = 0;
    endtask

    task automatic axi_read(input logic [31:0] addr, output logic [31:0] data);
        @(negedge clk);
        ARVALID = 1;
        ARADDR  = addr;
        @(posedge clk);
        while (ARREADY == 0) begin
            @(posedge clk);  // AR handshake 확인
        end
        @(negedge clk);
        ARVALID = 0;
        RREADY  = 1;
        wait (RVALID);
        @(posedge clk);  // 
        data = RDATA;
        @(negedge clk);
        RREADY = 0;
    endtask

    task automatic reference_model(input logic [31:0] matrix_a, matrix_b,
                                   output logic [31:0] expected0, expected1, expected2, expected3);
        logic [7:0] a00, a01, a10, a11;
        logic [7:0] b00, b01, b10, b11;

        a00 = matrix_a[7:0];
        a01 = matrix_a[15:8];
        a10 = matrix_a[23:16];
        a11 = matrix_a[31:24];

        b00 = matrix_b[7:0];
        b01 = matrix_b[15:8];
        b10 = matrix_b[23:16];
        b11 = matrix_b[31:24];

        expected0 = (a00 * b00) + (a01 * b10);
        expected1 = (a00 * b01) + (a01 * b11);
        expected2 = (a10 * b00) + (a11 * b10);
        expected3 = (a10 * b01) + (a11 * b11);
    endtask  //automatic

    task automatic check_result(input int expected0, expected1, expected2, expected3);
        $display("C00: expected=%0d, actual=%0d", expected0, result0_val);
        $display("C01: expected=%0d, actual=%0d", expected1, result1_val);
        $display("C10: expected=%0d, actual=%0d", expected2, result2_val);
        $display("C11: expected=%0d, actual=%0d", expected3, result3_val);
        if (result0_val !== expected0) begin
            $error("result0 incorrect: expected=%d, actual=%d", expected0, result0_val);
            error_count = error_count + 1;
        end
        if (result1_val !== expected1) begin
            $error("result1 incorrect: expected=%d, actual=%d", expected1, result1_val);
            error_count = error_count + 1;
        end
        if (result2_val !== expected2) begin
            $error("result2 incorrect: expected=%d, actual=%d", expected2, result2_val);
            error_count = error_count + 1;
        end
        if (result3_val !== expected3) begin
            $error("result3 incorrect: expected=%d, actual=%d", expected3, result3_val);
            error_count = error_count + 1;
        end
    endtask  //automatic

    task automatic tb_end();
        $display("\n========== TEST SUMMARY =========");
        $display("Errors : %0d", error_count);
        $display("Result : %s", (error_count == 0) ? "PASS" : "FAIL");
        $display("=================================");
    endtask

    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_AXI);

        clk = 0;
        reset = 1;

        AWVALID = 0;
        AWADDR = 0;
        WVALID = 0;
        WDATA = 0;
        BREADY = 0;
        ARVALID = 0;
        ARADDR = 0;
        RREADY = 0;

        matrix_a = $urandom;
        matrix_b = $urandom;

        $display("Matrix A = %h, Matrix B = %h", matrix_a, matrix_b);

        #20;
        reset = 0;
        // REG A
        axi_write(32'h04, matrix_a);
        // REG B
        axi_write(32'h08, matrix_b);
        // Start
        axi_write(32'h00, 32'h01);

        reference_model(matrix_a, matrix_b, expected0, expected1, expected2, expected3);

        // READ Done (polling)
        done_val = 32'h0;
        while (done_val != 32'd1) begin
            axi_read(32'h0C, done_val);
        end

        // Result0
        axi_read(32'h10, result0_val);

        // Result1
        axi_read(32'h14, result1_val);

        // Result2
        axi_read(32'h18, result2_val);

        // Result3
        axi_read(32'h1C, result3_val);

        check_result(expected0, expected1, expected2, expected3);

        $display("done_val=%0d, result0=%0d, result1=%0d, result2=%0d, result3=%0d", done_val,
                 result0_val, result1_val, result2_val, result3_val);
        tb_end();
        $finish;
    end
endmodule
