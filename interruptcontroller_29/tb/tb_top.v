`timescale 1ns/1ns

`include "../src/dut.v"

module tb_top;

    reg clk;
    reg rst;

    reg [3:0] irq;
    reg [3:0] irq_enable;
    reg [3:0] irq_mask;
    reg irq_ack;

    wire irq_valid;
    wire [1:0] irq_id;

    integer i;

 interrupt_controller DUT (.clk(clk),.rst(rst),.irq(irq),.irq_enable(irq_enable),.irq_mask(irq_mask),.irq_ack(irq_ack),.irq_valid(irq_valid),.irq_id(irq_id));

    always #5 clk = ~clk;

initial 
begin

    clk = 0;
    rst = 1'b1;
    irq = 4'b0000;
    irq_enable = 4'b0000;
    irq_mask = 4'b0000;
    irq_ack = 1'b0;

    #12;
    rst = 1'b0;
end
    task apply_irq(input [3:0] request);
    begin
        @(negedge clk);
        irq = request;

        $display("TIME=%0t IRQ=%b",
                 $time, irq);
    end
    endtask


    task acknowledge_irq;
    begin
        @(negedge clk);
        irq_ack = 1'b1;

        @(negedge clk);
        irq_ack = 1'b0;

        $display("TIME=%0t ACKNOWLEDGED",
                 $time);
    end
    endtask


    task display_result;
    begin
        #1;
   $display("TIME=%0t | PENDING=%b | ACTIVE=%b | VALID=%b | ID=%b",$time,DUT.pending,DUT.active_irq,irq_valid, irq_id);
    end
    endtask


   
task random_test;

    reg [3:0] random_irq;

    begin

        random_irq = $random;

        @(negedge clk);

        irq_enable = 4'b1111;
        irq_mask   = 4'b0000;

        irq = random_irq;

        $display("\nRANDOM TEST");
        $display("IRQ=%b ENABLE=%b MASK=%b",irq, irq_enable, irq_mask);

        @(posedge clk);
        #1;

        display_result();

        acknowledge_irq();

        @(posedge clk);
        #1;

        display_result();

    end

endtask

    initial begin

        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_top);

        clk = 0;
	rst = 1'b1;

	irq = 4'b0000;
	irq_enable = 4'b0000;
	irq_mask = 4'b0000;
	irq_ack = 1'b0;

	#12;
	rst = 1'b0;
        @(negedge clk);
        irq_enable = 4'b1111;
        irq_mask = 4'b0000;

        $display("\n========== DIRECTED TEST ==========");

        apply_irq(4'b1011);
        repeat(2) @(posedge clk);
        display_result();

        acknowledge_irq();
        display_result();

        acknowledge_irq();
        display_result();

        acknowledge_irq();
        display_result();


        $display("\n========== RANDOM TESTING ==========");

        for (i = 0; i < 10; i = i + 1) begin

            random_test();

        end

        $display("\n========== SIMULATION COMPLETED ==========");

        #20;
        $finish;

    end

endmodule

