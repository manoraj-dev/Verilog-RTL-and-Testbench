`timescale 1ns/1ns

module rr_arbiter (

    input  logic       clock,
    input  logic       reset,
    input  logic [3:0] req,
    output logic [3:0] grant
);

    logic [1:0] pointer_reg;
    logic [1:0] next_pointer;

    // Priority selection logic
    always_comb begin

        grant = 4'b0000;

        case (pointer_reg)

            2'b00: begin
                if      (req[0]) grant = 4'b0001;
                else if (req[1]) grant = 4'b0010;
                else if (req[2]) grant = 4'b0100;
                else if (req[3]) grant = 4'b1000;
            end

            2'b01: begin
                if      (req[1]) grant = 4'b0010;
                else if (req[2]) grant = 4'b0100;
                else if (req[3]) grant = 4'b1000;
                else if (req[0]) grant = 4'b0001;
            end

            2'b10: begin
                if      (req[2]) grant = 4'b0100;
                else if (req[3]) grant = 4'b1000;
                else if (req[0]) grant = 4'b0001;
                else if (req[1]) grant = 4'b0010;
            end

            2'b11: begin
                if      (req[3]) grant = 4'b1000;
                else if (req[0]) grant = 4'b0001;
                else if (req[1]) grant = 4'b0010;
                else if (req[2]) grant = 4'b0100;
            end

            default: grant = 4'b0000;

        endcase
    end

    // Next priority pointer logic
    always_comb begin

        next_pointer = pointer_reg;

        case (grant)

            4'b0001: next_pointer = 2'b01;
            4'b0010: next_pointer = 2'b10;
            4'b0100: next_pointer = 2'b11;
            4'b1000: next_pointer = 2'b00;

            default: next_pointer = pointer_reg;

        endcase
    end

    // Pointer register
    always_ff @(posedge clock) begin

        if (reset)
            pointer_reg <= 2'b00;

        else
            pointer_reg <= next_pointer;

    end

endmodule

