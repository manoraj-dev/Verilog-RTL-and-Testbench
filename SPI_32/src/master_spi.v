`timescale 1ns/1ns 


module spi_master (
    input wire clk,
    input wire rst,

    input wire start,
    input wire [7:0] tx_data,

    output reg [7:0] rx_data,
    output reg busy,
    output reg done,

    output reg sclk,
    output reg mosi,
    output reg cs_n,

    input wire miso
);

    reg [7:0] tx_shift;
    reg [7:0] rx_shift;
    reg [3:0] bit_count;
    reg [1:0] state;

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam TRANS = 2'b10;
    localparam FINISH = 2'b11;

    always @(posedge clk or posedge rst) begin

        if (rst) begin
            sclk      <= 1'b0;
            mosi      <= 1'b0;
            cs_n      <= 1'b1;
            busy      <= 1'b0;
            done      <= 1'b0;
            rx_data   <= 8'b0;
            tx_shift  <= 8'b0;
            rx_shift  <= 8'b0;
            bit_count <= 0;
            state     <= IDLE;
        end

        else begin

            done <= 1'b0;

            case (state)

                IDLE: begin
                    sclk <= 1'b0;
                    cs_n <= 1'b1;
                    busy <= 1'b0;

                    if (start) begin
                        tx_shift  <= tx_data;
                        rx_shift  <= 8'b0;
                        bit_count <= 0;

                        cs_n <= 1'b0;
                        busy <= 1'b1;
                        mosi <= tx_data[7];

                        state <= START;
                    end
                end

                START: begin
                    // Rising edge: sample MISO
                    sclk <= 1'b1;

                    rx_shift <= {rx_shift[6:0], miso};

                    state <= TRANS;
                end

                TRANS: begin
                    // Falling edge: shift next MOSI bit
                    sclk <= 1'b0;

                    if (bit_count == 7) begin
                        state <= FINISH;
                    end
                    else begin
                        tx_shift <= {tx_shift[6:0], 1'b0};
                        mosi <= tx_shift[6];
                        bit_count <= bit_count + 1'b1;

                        state <= START;
                    end
                end

                FINISH: begin
                    cs_n <= 1'b1;
                    sclk <= 1'b0;

                    rx_data <= rx_shift;
                    busy <= 1'b0;
                    done <= 1'b1;

                    state <= IDLE;
                end

            endcase
        end
    end

endmodule

