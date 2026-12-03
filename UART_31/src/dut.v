`timescale 1ns/1ns

`include "baudrate.v"
`include "uart_tx.v"
`include "uart_rx.v"

module uart #(
    parameter PARITY_EN  = 0,
    parameter PARITY_ODD = 0
)(
    input        clk,
    input        rst_n,
    // transmit side
    input  [7:0] tx_data,
    input        tx_start,
    output       tx_busy,
    output       tx_done,
    output       txd,
    // receive side
    input        rxd,
    output [7:0] rx_data,
    output       rx_valid,
    output       frame_err,
    output       parity_err
);
    wire tx_enb, rx_enb;

    baudrategenerator u_baud (.clk(clk), .tx_enb(tx_enb), .rx_enb(rx_enb));

    uart_tx #(.PARITY_EN(PARITY_EN), .PARITY_ODD(PARITY_ODD)) u_tx (
        .clk(clk), .rst_n(rst_n), .tx_enb(tx_enb),
        .tx_data(tx_data), .tx_start(tx_start),
        .tx_busy(tx_busy), .tx_done(tx_done), .txd(txd));

    uart_rx #(.PARITY_EN(PARITY_EN), .PARITY_ODD(PARITY_ODD)) u_rx (
        .clk(clk), .rst_n(rst_n), .rx_enb(rx_enb), .rxd(rxd),
        .rx_data(rx_data), .rx_valid(rx_valid),
        .frame_err(frame_err), .parity_err(parity_err));
endmodule
