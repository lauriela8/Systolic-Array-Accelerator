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

    always #5 clk = ~clk;

    task automatic axi_write(input logic [31:0] addr, input logic [31:0] data);
        AWVALID = 1;
        AWADDR = addr;
        WVALID  = 1;
        WDATA = data;
        @(posedge clk);  // AW/W 핸드셰이크 확정 (IDLE에서 READY 무조건 1)
        #1;
        AWVALID = 0;
        WVALID  = 0;
        BREADY  = 1;
        wait (BVALID);
        @(posedge clk);
        BREADY  = 0;
    endtask  //automatic

    task automatic axi_read(input logic [31:0]addr, output logic [31:0]data);
        ARVALID = 1;
        ARADDR  = addr;
        @(posedge clk);
        #1;
        ARVALID = 0;
        RREADY  = 1;
        wait (RVALID);
        data = RDATA;
        @(posedge clk);
        RREADY  = 0;
    endtask //automatic

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_AXI);

        clk   = 0;
        reset = 1;
        #20;
        reset = 0;
        @(posedge clk);
        // REG A
        axi_write(32'h04, 32'h04030201);
        // REG B
        axi_write(32'h08, 32'h08070605);
        // Start
        axi_write(32'h00, 32'h01);

        // READ Done (polling)
        done_val = 32'h0;
        while (done_val != 1) begin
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

        $display("done_val=%0d, result0=%0d, result1=%0d, result2=%0d, result3=%0d", done_val,
                 result0_val, result1_val, result2_val, result3_val);
        $display("REG_A=%h REG_B=%h", dut.AXI_W.REG_A, dut.AXI_W.REG_B);

        $finish;
    end
endmodule
