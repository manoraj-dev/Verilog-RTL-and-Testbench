`timescale 1ns/1ns
`include "../src/master_spi.v"
`include "../src/slave_spi.v"

module spi (

    input wire clk,
    input wire rst,
    input wire start,

    input wire [7:0] master_tx,
    input wire [7:0] slave_tx,

    output wire [7:0] master_rx,
    output wire [7:0] slave_rx,

    output wire busy,
    output wire done,
    output wire slave_done
);

    wire sclk;
    wire mosi;
    wire miso;
    wire cs_n;

    spi_master master (
        .clk(clk),
        .rst(rst),
        .start(start),
        .tx_data(master_tx),
        .rx_data(master_rx),
        .busy(busy),
        .done(done),
        .sclk(sclk),
        .mosi(mosi),
        .cs_n(cs_n),
        .miso(miso)
    );

    spi_slave slave (
        .rst(rst),
        .sclk(sclk),
        .cs_n(cs_n),
        .mosi(mosi),
        .tx_data(slave_tx),
        .miso(miso),
        .rx_data(slave_rx),
        .done(slave_done)
    );

endmodule

