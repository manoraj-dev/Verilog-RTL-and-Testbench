`timescale 1ns/1ns

module i2c_master (
    input clk, rst, start,
    input [6:0] slave_addr,
    input [7:0] data_in,
    inout sda, scl,
    output reg done,
    output reg ack_error
);

    parameter DIVIDER = 250;

    reg sda_low, scl_low;
    assign sda = sda_low ? 1'b0 : 1'bz;
    assign scl = scl_low ? 1'b0 : 1'bz;

    wire sda_in = sda;

    reg [15:0] count;
    wire tick = (count == DIVIDER-1);

    always @(posedge clk or posedge rst) begin
        if (rst) count <= 0;
        else if (tick) count <= 0;
        else count <= count + 1'b1;
    end

    localparam IDLE=0, START_A=1, START_B=2,
      A_LOW=3, A_HIGH=4, A_SAMPLE=5,
      ACK1_LOW=6, ACK1_HIGH=7, ACK1_SAMPLE=8,
      D_LOW=9, D_HIGH=10, D_SAMPLE=11,
      ACK2_LOW=12, ACK2_HIGH=13, ACK2_SAMPLE=14,
      STOP_A=15, STOP_B=16, STOP_C=17, FINISH=18;

    reg [4:0] state;
    reg [7:0] shift_reg;
    reg [3:0] bit_count;

    always @(posedge clk or posedge rst) begin
      if (rst) begin
        state<=IDLE;
        sda_low<=0;
        scl_low<=0;
        shift_reg<=0;
        bit_count<=0;
        done<=0;
        ack_error<=0;
      end
      else if (tick) begin
        case(state)
          IDLE: begin
            sda_low<=0;
            scl_low<=0;
            done<=0;
            if(start) begin
              ack_error<=0;
              state<=START_A;
            end
          end

          START_A: begin
            scl_low<=0;
            sda_low<=1;
            state<=START_B;
          end

          START_B: begin
            scl_low<=1;
            shift_reg<={slave_addr,1'b0};
            bit_count<=0;
            state<=A_LOW;
          end

          A_LOW: begin
            scl_low<=1;
            sda_low<=~shift_reg[7];
            state<=A_HIGH;
          end

          A_HIGH: begin
            scl_low<=0;
            state<=A_SAMPLE;
          end

          A_SAMPLE: begin
            scl_low<=1;
            shift_reg<={shift_reg[6:0],1'b0};
            if(bit_count==7) begin
              bit_count<=0;
              state<=ACK1_LOW;
            end else begin
              bit_count<=bit_count+1'b1;
              state<=A_LOW;
            end
          end

          ACK1_LOW: begin
            scl_low<=1;
            sda_low<=0;
            state<=ACK1_HIGH;
          end

          ACK1_HIGH: begin
            scl_low<=0;
            state<=ACK1_SAMPLE;
          end

          ACK1_SAMPLE: begin
            scl_low<=1;
            if(sda_in) begin
              ack_error<=1;
              state<=STOP_A;
            end else begin
              shift_reg<=data_in;
              bit_count<=0;
              state<=D_LOW;
            end
          end

          D_LOW: begin
            scl_low<=1;
            sda_low<=~shift_reg[7];
            state<=D_HIGH;
          end

          D_HIGH: begin
            scl_low<=0;
            state<=D_SAMPLE;
          end

          D_SAMPLE: begin
            scl_low<=1;
            shift_reg<={shift_reg[6:0],1'b0};
            if(bit_count==7) begin
              bit_count<=0;
              state<=ACK2_LOW;
            end else begin
              bit_count<=bit_count+1'b1;
              state<=D_LOW;
            end
          end

          ACK2_LOW: begin
            scl_low<=1;
            sda_low<=0;
            state<=ACK2_HIGH;
          end

          ACK2_HIGH: begin
            scl_low<=0;
            state<=ACK2_SAMPLE;
          end

          ACK2_SAMPLE: begin
            scl_low<=1;
            if(sda_in) ack_error<=1;
            state<=STOP_A;
          end

          STOP_A: begin
            scl_low<=1;
            sda_low<=1;
            state<=STOP_B;
          end

          STOP_B: begin
            scl_low<=0;
            sda_low<=1;
            state<=STOP_C;
          end

          STOP_C: begin
            scl_low<=0;
            sda_low<=0;
            state<=FINISH;
          end

          FINISH: begin
            done<=1;
            state<=IDLE;
          end

          default: state<=IDLE;
        endcase
      end
    end
endmodule

