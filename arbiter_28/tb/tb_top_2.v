`timescale 1ns/1ns

`include "../src/dut_2.v"

module tb_top_2;
   
    logic clock;
    logic reset;
    logic [3:0] req;
    logic [3:0] grant;

    rr_arbiter DUT (
        .clock (clock),
        .reset (reset),
        .req   (req),
        .grant (grant)
    );

    initial begin
        clock = 0;
        forever #5 clock = ~clock;
    end

    initial begin

        reset = 1;
        req   = 4'b0000;

        $display("------------------------------------");
        $display(" ROUND ROBIN ARBITER TESTBENCH");
        $display("------------------------------------");

        #10;
        reset = 0;

        req = 4'b0001;
        #10;
        $display("TEST 1: req=%b grant=%b", req, grant);

        req = 4'b1111;
        #10;
        $display("TEST 2: req=%b grant=%b", req, grant);

        #10;
        $display("TEST 3: req=%b grant=%b", req, grant);

        #10;
        $display("TEST 4: req=%b grant=%b", req, grant);

        #10;
        $display("TEST 5: req=%b grant=%b", req, grant);

        req = 4'b1100;
        #10;
        $display("TEST 6: req=%b grant=%b", req, grant);

        req = 4'b0000;
        #10;
        $display("TEST 7: req=%b grant=%b", req, grant);

        req = 4'b1111;
        #10;
        $display("TEST 8: req=%b grant=%b", req, grant);

        #20;

        $display("------------------------------------");
        $display(" TESTBENCH COMPLETED");
        $display("------------------------------------");

        $finish;
    end

    initial begin
        $monitor("Time=%0t | Reset=%b | Req=%b | Grant=%b",$time, reset, req, grant);
    end

endmodule

