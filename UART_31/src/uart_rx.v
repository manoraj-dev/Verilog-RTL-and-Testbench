`timescale 1ns/1ns

module uart_rx #(
    parameter PARITY_EN  = 0,
    parameter PARITY_ODD = 0
)(
    input            clk,
    input            rst_n,
    input            rx_enb,      
    input            rxd,        
    output reg [7:0] rx_data,   
    output reg       rx_valid,      
    output reg       frame_err,  
    output reg       parity_err     
);

    localparam [2:0] IDLE   = 3'd0,
                     START  = 3'd1,
                     DATA   = 3'd2,
                     PARITY = 3'd3,
                     STOP   = 3'd4;

    reg rxd_s1, rxd_s2;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rxd_s1 <= 1'b1;
            rxd_s2 <= 1'b1;
        end else begin
            rxd_s1 <= rxd;
            rxd_s2 <= rxd_s1;
        end
    end

    reg [2:0] state;
    reg [3:0] tick_cnt;    
    reg [2:0] bit_idx;
    reg [7:0] shreg;       

    wire par_exp = PARITY_ODD ? ~(^shreg) : (^shreg);   

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state      <= IDLE;
            tick_cnt   <= 4'd0;
            bit_idx    <= 3'd0;
            shreg      <= 8'd0;
            rx_data    <= 8'd0;
            rx_valid   <= 1'b0;
            frame_err  <= 1'b0;
            parity_err <= 1'b0;
        end else begin
            rx_valid <= 1'b0;                  

            case (state)
                // wait for falling edge (start bit)
                IDLE: if (!rxd_s2) begin
                    tick_cnt <= 4'd0;
                    state    <= START;
                end

                // go to the middle of the start bit (8 ticks) and re-check it
                START: if (rx_enb) begin
                    if (tick_cnt == 4'd7) begin
                        if (!rxd_s2) begin              // still low: real start bit
                            tick_cnt   <= 4'd0;
                            bit_idx    <= 3'd0;
                            parity_err <= 1'b0;
                            state      <= DATA;
                        end else begin
                            state <= IDLE;              // glitch, ignore
                        end
                    end else begin
                        tick_cnt <= tick_cnt + 4'd1;
                    end
                end

                // sample every 16 ticks = middle of each data bit
                DATA: if (rx_enb) begin
                    if (tick_cnt == 4'd15) begin
                        tick_cnt <= 4'd0;
                        shreg    <= {rxd_s2, shreg[7:1]};   // LSB arrives first
                        if (bit_idx == 3'd7)
                            state <= PARITY_EN ? PARITY : STOP;
                        else
                            bit_idx <= bit_idx + 3'd1;
                    end else begin
                        tick_cnt <= tick_cnt + 4'd1;
                    end
                end

                PARITY: if (rx_enb) begin
                    if (tick_cnt == 4'd15) begin
                        tick_cnt   <= 4'd0;
                        parity_err <= (rxd_s2 != par_exp);
                        state      <= STOP;
                    end else begin
                        tick_cnt <= tick_cnt + 4'd1;
                    end
                end

                // sample stop bit in its middle, then publish the byte
                STOP: if (rx_enb) begin
                    if (tick_cnt == 4'd15) begin
                        tick_cnt  <= 4'd0;
                        frame_err <= ~rxd_s2;       // stop bit must be 1
                        rx_data   <= shreg;
                        rx_valid  <= 1'b1;
                        state     <= IDLE;
                    end else begin
                        tick_cnt <= tick_cnt + 4'd1;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule
