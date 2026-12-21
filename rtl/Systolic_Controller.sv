`timescale 1ns / 1ps

module Systolic_Controller (
    input  logic       clk,
    input  logic       reset,
    input  logic       start,
    input  logic [7:0] a00,
    input  logic [7:0] a01,
    input  logic [7:0] a10,
    input  logic [7:0] a11,
    input  logic [7:0] b00,
    input  logic [7:0] b01,
    input  logic [7:0] b10,
    input  logic [7:0] b11,
    output logic [7:0] SA_a0,
    output logic [7:0] SA_a1,
    output logic [7:0] SA_b0,
    output logic [7:0] SA_b1,
    output logic       clear,
    output logic       done
);
    logic [1:0] counter;

    typedef enum {
        IDLE,
        LOAD,
        DONE
    } e_state;

    e_state c_state, n_state;

    always_ff @(posedge clk) begin
        if (reset) begin
            c_state <= IDLE;
            counter <= 0;
        end else begin
            c_state <= n_state;
            if (c_state == LOAD && counter < 2) begin
                counter <= counter + 1;
            end else if (c_state != LOAD) begin
                counter <= 0;
            end
        end
    end

    always_comb begin
        n_state = c_state;
        SA_a0   = 0;
        SA_a1   = 0;
        SA_b0   = 0;
        SA_b1   = 0;
        done    = 1'b0;
        clear = 1'b0;
        case (c_state)
            IDLE: begin
                if (start) begin
                    n_state = LOAD;
                    clear   = 1'b1;
                end
            end
            LOAD: begin
                if (counter == 0) begin
                    SA_a0 = a00;
                    SA_a1 = 0;
                    SA_b0 = b00;
                    SA_b1 = 0;
                end else if (counter == 1) begin
                    SA_a0 = a01;
                    SA_a1 = a10;
                    SA_b0 = b10;
                    SA_b1 = b01;
                end else if (counter == 2) begin
                    SA_a0   = 0;
                    SA_a1   = a11;
                    SA_b0   = 0;
                    SA_b1   = b11;
                    n_state = DONE;
                end
            end
            DONE: begin
                done = 1'b1;
                n_state = IDLE;
            end
        endcase
    end

endmodule
