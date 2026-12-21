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
            @(posedge clk); // AR handshake 확인
        end
        @(negedge clk);
        ARVALID = 0;
        RREADY  = 1;
        wait (RVALID);
        @(posedge clk); // 
        data = RDATA;
        @(negedge clk);
        RREADY = 0;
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

        #20;
        reset = 0;
        // REG A
        axi_write(32'h04, 32'h04030201);
        // REG B
        axi_write(32'h08, 32'h08070605);
        // Start
        axi_write(32'h00, 32'h01);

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

        $display("done_val=%0d, result0=%0d, result1=%0d, result2=%0d, result3=%0d", done_val,
                 result0_val, result1_val, result2_val, result3_val);

        $finish;
    end
endmodule
