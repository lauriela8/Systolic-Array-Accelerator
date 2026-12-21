`timescale 1ps / 1ps

module AC_AXI_R_Slave (
    input logic clk,
    input logic reset,
    // AR Channel
    input logic ARVALID,
    input logic [31:0] ARADDR,
    output logic ARREADY,
    // R Channel
    input logic RREADY,
    output logic [31:0] RDATA,
    output logic RVALID,
    output logic [1:0] RRESP,
    // Input from SC
    input logic done,
    input logic [31:0] SA_acc_out0,
    input logic [31:0] SA_acc_out1,
    input logic [31:0] SA_acc_out2,
    input logic [31:0] SA_acc_out3
);

    logic [31:0] addr_reg;
    logic keep_done;

    typedef enum {
        IDLE,
        RESP
    } e_state;

    e_state c_state, n_state;

    always_ff @(posedge clk) begin
        if (reset) begin
            addr_reg <= 0;
        end else if (ARVALID && ARREADY) begin
            addr_reg <= ARADDR;
        end
        if (reset) begin
            keep_done <= 0;
        end else if (done) begin
            keep_done <= 1;
        end else if (addr_reg == 16'h0C && (RVALID && RREADY)) begin
            keep_done <= 0;
        end
    end
    
    always_ff @(posedge clk) begin
        if (reset) begin
            c_state <= IDLE;
        end else begin
            c_state <= n_state;
        end
    end

    always_comb begin
        n_state = c_state;
        ARREADY = 1'b0;
        RVALID = 1'b0;
        RRESP = 2'b00;
        RDATA = 32'b0;
        case (c_state)
            IDLE: begin
                ARREADY = 1'b1;
                if (ARVALID && ARREADY) begin
                    n_state = RESP;
                end
            end
            RESP: begin
                RVALID = 1'b1;
                if (RREADY) begin
                    n_state = IDLE;
                end
                case (addr_reg)
                    16'h0C: RDATA = keep_done;
                    16'h10: RDATA = SA_acc_out0;
                    16'h14: RDATA = SA_acc_out1;
                    16'h18: RDATA = SA_acc_out2;
                    16'h1C: RDATA = SA_acc_out3;
                    default: RDATA = 32'b0;
                endcase
            end
        endcase
    end

endmodule