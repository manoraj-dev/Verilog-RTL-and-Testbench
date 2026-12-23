`timescale 1ns/1ns

`include "../src/master_i2c.v"
`include "../src/slave_i2c.v"


module i2c_top (
    input clk,
    input rst,
    input start,

    input [6:0] slave_addr,
    input [7:0] data_in,

    output done,
    output ack_error,

    output [7:0] received_data,
    output data_valid,

    inout sda,
    inout scl
);

    // I2C Master
    i2c_master master (
        .clk(clk),
        .rst(rst),
        .start(start),

        .slave_addr(slave_addr),
        .data_in(data_in),

        .sda(sda),
        .scl(scl),

        .done(done),
        .ack_error(ack_error)
    );

    // I2C Slave
    i2c_slave slave (
        .clk(clk),
        .rst(rst),

        .sda(sda),
        .scl(scl),

        .received_data(received_data),
        .data_valid(data_valid)
    );

endmodule


