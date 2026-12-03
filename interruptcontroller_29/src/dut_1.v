`timescale 1ns/1ns

module intr_ctrl (

    input wire clk,
    input wire rst,

    input wire [3:0] irq,
    input wire [3:0] irq_enable,
    input wire [3:0] irq_mask,
    input wire mode,
    input wire [7:0] priority_cfg,
    input wire irq_ack,
    output reg irq_valid,
    output reg [1:0] irq_id

);

    localparam IDLE  = 1'b0;
    localparam SERVE = 1'b1;

    reg state;

    reg [3:0] pending;
    reg [1:0] scan_ptr;
    reg [1:0] selected_reg;

    // Priority selection
    reg [1:0] priority_id;
    reg priority_found;
    reg [3:0] clear_mask;
    wire [3:0] active_irq;

    integer i;

    assign active_irq = pending & irq_enable & ~irq_mask;


    always @(*) begin

        priority_id = 2'b00;
        priority_found = 1'b0;

        for (i = 0; i < 4; i = i + 1) begin

            if (!priority_found &&
                active_irq[priority_cfg[i*2 +: 2]]) begin

                priority_id = priority_cfg[i*2 +: 2];
                priority_found = 1'b1;

            end

        end

    end

    always @(*) begin

        irq_valid = 1'b0;
        irq_id = selected_reg;

        if (state == SERVE) begin
            irq_valid = 1'b1;
        end

    end

    //  Clear acknowledged interrupt
    always @(*) begin

        clear_mask = 4'b0000;

        if (state == SERVE && irq_ack)
            clear_mask[selected_reg] = 1'b1;

    end

    //  Pending register
    always @(posedge clk or posedge rst) begin

        if (rst)
            pending <= 4'b0000;

        else
            pending <= (pending & ~clear_mask) | irq;

    end


    // FSM
    always @(posedge clk or posedge rst) begin

        if (rst) begin

            state <= IDLE;
            scan_ptr <= 2'b00;
            selected_reg <= 2'b00;

        end

        else begin

            case (state)

                IDLE: begin

                 // Polling mode
                    if (mode == 1'b0) begin

                        if (active_irq[scan_ptr]) begin

                            selected_reg <= scan_ptr;
                            state <= SERVE;

                        end

                        else begin

                            scan_ptr <= scan_ptr + 1'b1;

                        end

                    end

                    // Custom priority mode
                    else begin

                        if (priority_found) begin

                            selected_reg <= priority_id;
                            state <= SERVE;

                        end

                    end

                end


                SERVE: begin

                    // Wait for CPU acknowledgement
                    if (irq_ack) begin

                        state <= IDLE;
                        scan_ptr <= selected_reg + 1'b1;

                    end

                end


                default: begin

                    state <= IDLE;

                end

            endcase

        end

    end

endmodule
