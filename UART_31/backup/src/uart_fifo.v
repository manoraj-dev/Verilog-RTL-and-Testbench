`timescale 1ns/1nsi

module fifo #(parameter WIDTH=8, DEPTH=16)(
input clk,
input rst,
input [WIDTH-1:0] d_in,
input wr_en,
input rd_en,
output reg [WIDTH-1:0] d_out,
output  full,
output  empty
);

reg [WIDTH-1:0] mem[0:DEPTH-1:0];
reg[3:0] wr_ptr;
reg[3:0] rd_ptr;
reg[4:0] count;

always @(posedge clk or posedgde rst)
begin
 if(rst)
   begin
wr_ptr<=0;
rd_ptr<=0;
count<=0;
d_out<=0;
   end 
 else 
   begin
if(wr_en && !full)begin
mem[wr_ptr] <=din;
wr_ptr <= wr_ptr+1;
count = count+1;
end 

if(rd_en && !empty)begin
d_out <= mem[rd_ptr];
rd_ptr <=rd_ptr+1;
count=connt -1;
end 
end
end 
assign empty=(count ==0);
assign full= (count ==DEPTH);
endmodule 


module uart #(parameter CLK_FREQ=50000000, BAUD=115200)(
    input clk,
    input rstt,
    input rx,
    output reg tx,
    input [7:0] tx_data,
    input tx_start,
    output reg tx_busy,
    output reg [7:0] rx_data,
    output reg rx_ready
);

 localparam CLOCKS_PER_BIT = CLK_FREQ / BAUD;



