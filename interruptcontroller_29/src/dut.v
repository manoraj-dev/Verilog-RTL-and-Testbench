`timescale 1ns/1ns


module interrupt_controller (
    
    input wire clk,
    input wire rst,
    input wire [3:0] irq,
    input wire [3:0] irq_enable,
    input wire [3:0] irq_mask,
    input wire irq_ack,
    output reg irq_valid,
    output reg [1:0] irq_id
);

    reg [3:0] pending;
    reg [3:0] clear_mask;

    wire [3:0] active_irq;

    assign active_irq = pending & irq_enable & ~irq_mask;

    always @(*) begin
        irq_valid  = 1'b0;
        irq_id     = 2'b00;
        clear_mask = 4'b0000;

        if (active_irq[3]) begin
            irq_valid = 1'b1;
            irq_id = 2'b11;
        end
        else if (active_irq[2]) begin
            irq_valid = 1'b1;
            irq_id = 2'b10;
        end
        else if (active_irq[1]) begin
            irq_valid = 1'b1;
            irq_id = 2'b01;
        end
        else if (active_irq[0]) begin
            irq_valid = 1'b1;
            irq_id = 2'b00;
        end

        if (irq_ack && irq_valid)
            clear_mask[irq_id] = 1'b1;
    end

    always @(posedge clk or posedge rst) begin
        if (rst)
            pending <= 4'b0000;
        else
            pending <= (pending & ~clear_mask) | irq;
    end

endmodule

 
