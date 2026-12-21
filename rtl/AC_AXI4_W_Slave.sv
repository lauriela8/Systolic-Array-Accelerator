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

    assign a00 = REG_A[7:0];
    assign a01 = REG_A[15:8];
    assign a10 = REG_A[23:16];
    assign a11 = REG_A[31:24];
    assign b00 = REG_B[7:0];
    assign b01 = REG_B[15:8];
    assign b10 = REG_B[23:16];
    assign b11 = REG_B[31:24];

    typedef enum {
        IDLE,
        RESP
    } e_state;

    e_state c_state, n_state;

    always_ff @(posedge clk) begin
        if (reset) begin
            c_state <= IDLE;
            REG_A <= 32'd0;
            REG_B <= 32'd0;
        end else begin
            c_state <= n_state;
            if (AWVALID && WVALID && c_state == IDLE) begin
                if (AWADDR[4:2] == 3'd1) REG_A <= WDATA;
                else if (AWADDR[4:2] == 3'd2) REG_B <= WDATA;
            end
        end
    end

    always_comb begin
        n_state = c_state;
        start = 1'b0;
        AWREADY = 1'b0;
        WREADY = 1'b0;
        BVALID = 1'b0;
        BRESP = 2'b00;
        case (c_state)
            IDLE: begin
                AWREADY = 1'b1;
                WREADY  = 1'b1;
                if (AWVALID && WVALID) begin
                    n_state = RESP;
                    if (AWADDR[4:2] == 3'd0 && WDATA[0]) begin
                        start = 1;
                    end
                end
            end
            RESP: begin
                BVALID = 1'b1;
                if (BREADY) begin 
                    n_state = IDLE;
                end
            end
        endcase
    end

endmodule
