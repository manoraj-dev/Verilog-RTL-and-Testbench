`timescale 1ns/1ns

module spi_slave (
    input wire rst,
    input wire sclk,
    input wire cs_n,
    input wire mosi,

    input wire [7:0] tx_data,
    output wire miso,

    output reg [7:0] rx_data,
    output reg done
);

    reg [7:0] rx_shift;
    reg [3:0] bit_count;

    assign miso = (!cs_n && bit_count < 8)
                  ? tx_data[7-bit_count] : 1'b0;

always @(posedge sclk or posedge rst) begin

    if (rst) begin
        rx_shift <= 8'b0;
        rx_data  <= 8'b0;
        bit_count <= 0;
        done <= 0;
    end

    else if (cs_n) begin
        bit_count <= 0;
        done <= 0;
    end

    else begin

        done <= 0;

        rx_shift <= {rx_shift[6:0], mosi};

        if (bit_count == 7) begin
            rx_data <= {rx_shift[6:0], mosi};
            bit_count <= 0;
            done <= 1;
        end

        else begin
            bit_count <= bit_count + 1'b1;
        end

    end
    end
    endmodule
