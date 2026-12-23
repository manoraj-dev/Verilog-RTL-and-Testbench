`timescale 1ns/1ns

module i2c_slave (
    input clk,
    input rst,

    inout sda,
    inout scl,

    output reg [7:0] received_data,
    output reg data_valid
);

    parameter SLAVE_ADDR = 7'h50;

    reg sda_low;
    assign sda = sda_low ? 1'b0 : 1'bz;

    wire sda_in = sda;
    wire scl_in = scl;

    reg scl_prev;
    reg sda_prev;

    wire scl_rise = scl_in && !scl_prev;
    wire scl_fall = !scl_in && scl_prev;

    wire start_detect = sda_prev && !sda_in && scl_in;
    wire stop_detect  = !sda_prev && sda_in && scl_in;

    localparam IDLE      = 3'd0,
               ADDRESS   = 3'd1,
               ACK_ADDR  = 3'd2,
               DATA      = 3'd3,
               ACK_DATA  = 3'd4;

    reg [2:0] state;

    reg [7:0] shift_reg;
    reg [3:0] bit_count;

    reg ack_active;

    always @(posedge clk or posedge rst) begin

        if (rst) begin
            state <= IDLE;

            scl_prev <= 1'b1;
            sda_prev <= 1'b1;

            sda_low <= 0;

            shift_reg <= 0;
            bit_count <= 0;

            received_data <= 0;
            data_valid <= 0;

            ack_active <= 0;
        end

        else begin

            scl_prev <= scl_in;
            sda_prev <= sda_in;

            data_valid <= 0;

            if (stop_detect) begin
                state <= IDLE;
                sda_low <= 0;
                bit_count <= 0;
                ack_active <= 0;
            end

            else if (start_detect) begin
                state <= ADDRESS;
                sda_low <= 0;
                bit_count <= 0;
                shift_reg <= 0;
                ack_active <= 0;
            end

            else begin

                case (state)

                    IDLE: begin
                        sda_low <= 0;
                    end

                    ADDRESS: begin

                        if (scl_rise) begin

                            shift_reg <= {
                                shift_reg[6:0], sda_in
                            };

                            if (bit_count == 7) begin

                                bit_count <= 0;

                                if ({
                                    shift_reg[6:0], sda_in
                                } == {SLAVE_ADDR, 1'b0}) begin

                                    state <= ACK_ADDR;
                                    ack_active <= 0;

                                end
                                else begin
                                    state <= IDLE;
                                end

                            end
                            else begin
                                bit_count <= bit_count + 1'b1;
                            end

                        end
                    end

                    ACK_ADDR: begin

                        if (scl_fall && !ack_active) begin
                            sda_low <= 1;
                            ack_active <= 1;
                        end

                        else if (scl_fall && ack_active) begin
                            sda_low <= 0;
                            ack_active <= 0;
                            state <= DATA;
                        end

                    end

                    DATA: begin

                        if (scl_rise) begin

                            shift_reg <= {
                                shift_reg[6:0], sda_in
                            };

                            if (bit_count == 7) begin

                                received_data <= {
                                    shift_reg[6:0], sda_in
                                };

                                data_valid <= 1;
                                bit_count <= 0;
                                state <= ACK_DATA;
                                ack_active <= 0;

                            end
                            else begin
                                bit_count <= bit_count + 1'b1;
                            end

                        end
                    end

                    ACK_DATA: begin

                        if (scl_fall && !ack_active) begin
                            sda_low <= 1;
                            ack_active <= 1;
                        end

                        else if (scl_fall && ack_active) begin
                            sda_low <= 0;
                            ack_active <= 0;
                            state <= DATA;
                        end

                    end

                    default: begin
                        state <= IDLE;
                        sda_low <= 0;
                    end

                endcase

            end
        end
    end

endmodule

