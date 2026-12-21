`timescale 1ns / 1ps

module tb_AXI_W ();
    logic        PCLK;
    logic        PRESET;
    logic        transfer;
    logic [31:0] addr;
    logic [31:0] wdata;
    logic [31:0] rdata;
    logic        write;
    logic        w_ready;
    logic        r_ready;
    logic        AWREADY;
    logic        WREADY;
    logic        BVALID;
    logic        AWVALID;
    logic        WVALID;
    logic        BREADY;
    logic [31:0] AWADDR;
    logic [31:0] WDATA;
    logic        ARVALID;
    logic        RREADY;
    logic [31:0] ARADDR;
    logic        ARREADY;
    logic        RVALID;
    logic [31:0] RDATA;
    logic [ 1:0] BRESP;


    AXI_W_Master dut1 (
        .*,
        .ready(w_ready)
    );
    AXI_Slave dut2 (.*);
    AXI_R_Master dut3 (
        .*,
        .ready(r_ready)
    );

    always #5 PCLK = ~PCLK;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_AXI_W);
        PCLK = 0;
        PRESET = 1;
        transfer = 0;
        write = 0;
        addr = 0;
        wdata = 0;
        #20;
        PRESET = 0;
        #20;
        //WRITE START
        transfer = 1;
        addr = 32'h0000_0004;
        wdata = 32'hDEAD_BEEF;
        write = 1;
        @(posedge w_ready);
        transfer = 0;
        write = 0;
        @(posedge PCLK);
        // WRITE END
        // READ START
        transfer = 1;
        write = 0;
        addr = 32'h0000_0004;
        @(posedge r_ready);
        $display("1: rdata=%h RDATA=%h RVALID=%b r_c_state 확인불가", rdata, RDATA, RVALID);
        @(posedge PCLK);
        $display("2: rdata=%h RDATA=%h RVALID=%b", rdata, RDATA, RVALID);
        @(posedge PCLK);
        $display("3: rdata=%h RDATA=%h RVALID=%b", rdata, RDATA, RVALID);
        $display("RDATA = %h", RDATA);
        $display("rdata = %h", rdata);
        $display("rdata = %h", rdata);
        if (rdata == 32'hDEAD_BEEF) $display("READ PASS");
        else $display("READ FAIL");
        transfer = 0;
        #100;
        $finish;
    end
endmodule
