`timescale 1ns/1ns
module uart_tx #(
    parameter PARITY_EN  = 0,   // 1 = send a parity bit
    parameter PARITY_ODD = 0    // 0 = even parity, 1 = odd parity
)(
    input            clk,
    input            rst_n,
    input            tx_enb,
    input      [7:0] tx_data,       
    input            tx_start,     
    output reg       tx_busy,     
    output reg       tx_done, 
    output reg       txd        
);

    localparam [2:0] IDLE   = 3'd0,
                     START  = 3'd1,
                     DATA   = 3'd2,
                     PARITY = 3'd3,
                     STOP   = 3'd4,
                     DONE   = 3'd5;

    reg [2:0] state;
    reg [7:0] shreg;     // TX shift register
    reg [2:0] bit_idx;   // which data bit is being sent
    reg       par_bit;   // parity bit to send

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state   <= IDLE;
            shreg   <= 8'd0;
            bit_idx <= 3'd0;
            par_bit <= 1'b0;
            tx_busy <= 1'b0;
            tx_done <= 1'b0;
            txd     <= 1'b1;            // line idles high
        end else begin
            tx_done <= 1'b0;            // default: pulse lasts one clock

            case (state)
                IDLE: begin
                    txd <= 1'b1;
                    if (tx_start) begin
                        shreg   <= tx_data;                             
                        par_bit <= PARITY_ODD ? ~(^tx_data) : (^tx_data); 
                        tx_busy <= 1'b1;
                        state   <= START;
                    end
                end

                DATA: if (tx_enb) begin
                    txd   <= shreg[0];                
		    shreg <= {1'b0, shreg[7:1]};       // shift right
                    if (bit_idx == 3'd7)
                        state <= PARITY_EN ? PARITY : STOP;
                    else
                        bit_idx <= bit_idx + 3'd1;
                end

                PARITY: if (tx_enb) begin
                    txd   <= par_bit;
                    state <= STOP;
                end

                STOP: if (tx_enb) begin
                    txd   <= 1'b1;                     // stop bit
                    state <= DONE;
                end

                DONE: if (tx_enb) begin                // stop bit has lasted a full bit time
                    tx_busy <= 1'b0;
                    tx_done <= 1'b1;
                    state   <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule
