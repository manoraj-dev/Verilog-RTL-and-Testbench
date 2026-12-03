`timescale 1ns/1ns

`include "../src/dut.v"

module tb_top;
    reg        clk = 0, rst_n = 0;
    reg  [7:0] tx_data = 0;
    reg        tx_start = 0;
    wire       tx_busy, tx_done, txd;
    wire [7:0] rx_data;
    wire       rx_valid, frame_err, parity_err;

    uart #(.PARITY_EN(1), .PARITY_ODD(0)) dut (
        .clk(clk), .rst_n(rst_n),
        .tx_data(tx_data), .tx_start(tx_start),
        .tx_busy(tx_busy), .tx_done(tx_done), .txd(txd),
        .rxd(txd),                          
	.rx_data(rx_data), .rx_valid(rx_valid),
        .frame_err(frame_err), .parity_err(parity_err)
);

    always #10 clk = ~clk;                        

    reg [7:0] expected;
    integer   pass = 0, fail = 0;

    always @(posedge clk) if (rx_valid) begin
        if (rx_data === expected && !frame_err && !parity_err) begin
            pass = pass + 1;
            $display("PASS: sent %h got %h", expected, rx_data);
        end else begin
            fail = fail + 1;
            $display("FAIL: sent %h got %h ferr=%b perr=%b",
                     expected, rx_data, frame_err, parity_err);
        end
    end

    task send(input [7:0] d);
    begin
        @(posedge clk);
        expected <= d;
        tx_data  <= d;
        tx_start <= 1'b1;
        @(posedge clk);
        tx_start <= 1'b0;
        @(posedge tx_done);
        repeat (20) @(posedge clk);
    end
    endtask

    initial begin
	     // Add signals to VCD waveforms

      $dumpfile("waveform.vcd");
      $dumpvars(0,tb_top);

        #100 rst_n = 1;
        #100;
        send(8'hA5);
        send(8'h3C);
        send(8'h00);
        send(8'hFF);
        send(8'h55);
        $display("Done: %0d passed, %0d failed", pass, fail);
        $finish;
    end

    initial begin                                    // watchdog
        #2000;
        $display("TIMEOUT");
        $finish;
    end
endmodule

