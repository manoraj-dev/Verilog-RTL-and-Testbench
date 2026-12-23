`timescale 1ns/1ns

`include "../src/dut.v"

module tb_top;

    reg clk;
    reg rst;
    reg start;

    reg [6:0] slave_addr;
    reg [7:0] data_in;

    wire done;
    wire ack_error;

    wire [7:0] received_data;
    wire data_valid;

    tri1 sda;
    tri1 scl;

    i2c_top dut (
        .clk(clk),
        .rst(rst),
        .start(start),

        .slave_addr(slave_addr),
        .data_in(data_in),

        .done(done),
        .ack_error(ack_error),

        .received_data(received_data),
        .data_valid(data_valid),

        .sda(sda),
        .scl(scl)
    );

    always #10 clk = ~clk;

    initial begin

        clk = 0;
        rst = 1;
        start = 0;

        slave_addr = 7'h50;
        data_in = 8'hA5;

        #100;
        rst = 0;

        #200;

        start = 1;
        repeat(300) @(posedge clk);
        start = 0;

        wait(done == 1);

        #100;

        $display("--------------------------------");
        $display("       I2C TEST RESULT           ");
        $display("--------------------------------");

        $display("Slave Address : %h", slave_addr);
        $display("Transmit Data : %h", data_in);
        $display("Received Data : %h", received_data);
        $display("Data Valid    : %b", data_valid);
        $display("ACK Error     : %b", ack_error);

        if ((received_data == data_in) &&
            (ack_error == 0)) begin

            $display("I2C TEST PASSED");

        end
        else begin

            $display("I2C TEST FAILED");

        end

        $display("--------------------------------");

        #200;
        $finish;

    end

   initial begin
	$dumpfile("waveform.vcd");
	$dumpvars(0, tb_top);
end

endmodule
