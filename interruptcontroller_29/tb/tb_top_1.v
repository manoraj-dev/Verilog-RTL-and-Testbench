`timescale 1ns/1ns

`include "../src/dut_1.v"

module tb_top_1;

    reg clk;
    reg rst;
    reg [3:0] irq;
    reg [3:0] irq_enable;
    reg [3:0] irq_mask;
    reg mode;
    reg [7:0] priority_cfg;
    reg irq_ack;

    wire irq_valid;
    wire [1:0] irq_id;

intr_ctrl DUT (.clk(clk),.rst(rst),.irq(irq),.irq_enable(irq_enable),.irq_mask(irq_mask),.mode(mode),.priority_cfg(priority_cfg),.irq_ack(irq_ack),.irq_valid(irq_valid),.irq_id(irq_id));

    always #5 clk = ~clk;


    initial begin

        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_top_1);

        clk = 0;
        rst = 1;

        irq = 4'b0000;
        irq_enable = 4'b1111;
        irq_mask = 4'b0000;

        mode = 0;
        priority_cfg = 8'b00100111;
        irq_ack = 0;

        repeat(2) @(posedge clk);
        #1 rst = 0;


        // TEST 1: POLLING MODE

        $display("\n--- TEST 1: POLLING MODE ---");

        @(negedge clk);
        mode = 0;
        irq = 4'b1010;

        // Wait until interrupt is selected
        wait(irq_valid == 1'b1);

        #1;
        $display("Polling: IRQ_ID = %b, VALID = %b",
                  irq_id, irq_valid);

        // Remove incoming request
        @(negedge clk);
        irq = 4'b0000;
        irq_ack = 1;

        @(negedge clk);
        irq_ack = 0;

        repeat(2) @(posedge clk);


        // TEST 2: CUSTOM PRIORITY MODE

        $display("\n--- TEST 2: CUSTOM PRIORITY MODE ---");

        @(negedge clk);
        rst = 1;

        @(negedge clk);
        rst = 0;

        // Apply custom priority configuration
        mode = 1;
        priority_cfg = 8'b00100111;

        // Same interrupt requests
        irq = 4'b1010;

        // Wait until interrupt is selected
        wait(irq_valid == 1'b1);

        #1;
        $display("Custom Priority: IRQ_ID = %b, VALID = %b",
                  irq_id, irq_valid);

        // CPU acknowledgement
        @(negedge clk);
        irq = 4'b0000;
        irq_ack = 1;

        @(negedge clk);
        irq_ack = 0;

        repeat(2) @(posedge clk);

        $display("\n--- SIMULATION COMPLETED ---");

        $finish;

    end

endmodule

