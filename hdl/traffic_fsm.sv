`timescale 1ns / 1ps

module traffic_fsm(
    input logic clk,
    input logic second_tick,
    input logic rst,
    input logic pedestrian_press,
    output logic l2,
    output logic l1,
    output logic l0
    );
    
    typedef enum logic [1:0] {
        GREEN,
        YELLOW,
        RED,
        REDX
    } state_t;
    
    state_t curr_state, next_state;
    logic pedestrian_wait;
    logic [5:0] countdown;
    
    always_ff @(posedge clk) begin
        if (rst) begin
            curr_state <= GREEN;
            countdown <= 6'd50;
            pedestrian_wait <= 1'b0;
        end else begin
            if (pedestrian_press) begin
                pedestrian_wait <= 1'b1;
            end else if ((second_tick) && (next_state == REDX) && (countdown == 6'd0)) begin
                pedestrian_wait <= 1'b0;
            end
            
            if (second_tick) begin
                if (countdown > 6'd0) begin
                    countdown <= countdown - 6'd1;
                end else begin
                    curr_state <= next_state;
                    case (next_state)
                        GREEN: countdown <= 6'd50;
                        YELLOW: countdown <= 6'd5;
                        RED: countdown <= 6'd55;
                        REDX: countdown <= 6'd55;
                        default: countdown <= 6'd50;
                    endcase
                end
            end
            
            if ((pedestrian_press) && (curr_state == GREEN) && (countdown > 6'd15)) begin
                countdown <= 6'd15;
            end
        end
    end
    
    always_comb begin
        next_state = curr_state;
        case (curr_state)
            GREEN: next_state = YELLOW;
            YELLOW: begin
                if (pedestrian_wait) begin
                    next_state = REDX;
                end else begin
                    next_state = RED;
                end
            end
            RED: next_state = GREEN;
            REDX: next_state = GREEN;
            default: next_state = GREEN;
        endcase
    end
    
    always_comb begin
        case (curr_state)
            GREEN: begin
                l2 = 1'b0;
                l1 = 1'b0;
                l0 = 1'b1;
            end
            YELLOW: begin
                l2 = 1'b0;
                l1 = 1'b1;
                l0 = 1'b1;
            end
            RED: begin
                l2 = 1'b0;
                l1 = 1'b1;
                l0 = 1'b0;
            end
            REDX: begin
                l2 = 1'b1;
                l1 = 1'b1;
                l0 = 1'b0;
            end
            default: begin
                l2 = 1'b0;
                l1 = 1'b1;
                l0 = 1'b0;
            end
        endcase
    end
endmodule
