`timescale 1ps / 1ps

module AC_AXI_W_Slave (
    input logic clk,
    input logic reset,
    input logic done,
    // AW Channel
    input logic AWVALID,
    output logic AWREADY,
    input logic [31:0] AWADDR,
    // W Channel
    input logic WVALID,
    output logic WREADY,
    input logic [31:0] WDATA,
    // B Channel
    input logic BREADY,
    output logic BVALID,
    output logic [1:0] BRESP,
    // Output
    output logic start,
    output logic [7:0] a00,
    output logic [7:0] a01,
    output logic [7:0] a10,
    output logic [7:0] a11,
    output logic [7:0] b00,
    output logic [7:0] b01,
    output logic [7:0] b10,
    output logic [7:0] b11
);
    logic [31:0] REG_A, REG_B;
    logic [31:0] awaddr_reg;
    logic        aw_received;
    logic [31:0] wdata_reg;
    logic        w_received;

    assign a00 = REG_A[7:0];
    assign a01 = REG_A[15:8];
    assign a10 = REG_A[23:16];
    assign a11 = REG_A[31:24];
    assign b00 = REG_B[7:0];
    assign b01 = REG_B[15:8];
    assign b10 = REG_B[23:16];
    assign b11 = REG_B[31:24];

    assign AWREADY = !aw_received;
    assign WREADY = !w_received;

    always_ff @(posedge clk) begin
        if (reset) begin
            aw_received <= 1'b0;
            awaddr_reg  <= 32'd0;
        end else begin
            if (AWVALID && AWREADY) begin
                awaddr_reg  <= AWADDR;
                aw_received <= 1'b1;
            end else if (BVALID && BREADY) begin
                aw_received <= 1'b0;
            end
        end
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            w_received <= 1'b0;
            wdata_reg  <= 32'd0;
        end else begin
            if (WVALID && WREADY) begin
                wdata_reg  <= WDATA;
                w_received <= 1'b1;
            end else if (BVALID && BREADY) begin
                w_received <= 1'b0;
            end
        end
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            REG_A   <= 32'd0;
            REG_B   <= 32'd0;
            BVALID  <= 1'b0;
            start   <= 1'b0;
            BRESP <= 2'b00;
        end else begin
            start   <= 1'b0;
            if (aw_received && w_received && !BVALID) begin
                BRESP <= 2'b00;
                case (awaddr_reg[4:2])
                    3'd0: start <= wdata_reg[0];
                    3'd1: REG_A <= wdata_reg;
                    3'd2: REG_B <= wdata_reg;
                    default: BRESP <= 2'b10;
                endcase
                BVALID <= 1'b1;
            end else if (BVALID && BREADY) begin
                BVALID <= 1'b0;
            end
        end
    end

endmodule
