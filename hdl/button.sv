`timescale 1ns / 1ps

module button(
    input logic clk,
    input logic btn,
    output logic pedestrian_press
    );
    logic btn_sync, curr_btn_state;
    logic prev_btn_state = 1'b0;
    
    always_ff @(posedge clk) begin
        btn_sync <= btn;
        curr_btn_state <= btn_sync;
        prev_btn_state <= curr_btn_state;
    end
    
    assign pedestrian_press = (curr_btn_state == 1'b1) && (prev_btn_state == 1'b0);
endmodule
