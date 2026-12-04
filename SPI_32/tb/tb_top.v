`timescale 1ns/1ns

`include "../src/dut.v"

module tb_top;

    reg clk;
    reg rst;
    reg start;

    reg [7:0] master_tx;
    reg [7:0] slave_tx;

    wire [7:0] master_rx;
    wire [7:0] slave_rx;

    wire busy;
    wire done;
    wire slave_done;

    spi dut (
        .clk(clk),
        .rst(rst),
        .start(start),

        .master_tx(master_tx),
        .slave_tx(slave_tx),

        .master_rx(master_rx),
        .slave_rx(slave_rx),

        .busy(busy),
        .done(done),
        .slave_done(slave_done)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

initial begin
    $dumpfile("waveform.vcd");
    $dumpvars(0, tb_top);
end
initial begin
        rst = 1;
        start = 0;

        master_tx = 8'hA5;
        slave_tx = 8'h3C;

        #20;
        rst = 0;

        #20;
        start = 1;

        #10;
        start = 0;

        wait(done == 1);

        #10;

        $display("--------------------------------");
        $display("SPI COMMUNICATION RESULTS");
        $display("--------------------------------");

        $display("Master TX : %h", master_tx);
        $display("Master RX : %h", master_rx);

        $display("Slave TX  : %h", slave_tx);
        $display("Slave RX  : %h", slave_rx);

        if ((master_rx == slave_tx) &&
            (slave_rx == master_tx)) begin

            $display("TEST PASSED");
        end
        else begin
            $display("TEST FAILED");
        end

        #20;
        $finish;

    end

endmodule

