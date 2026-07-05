`timescale 1ns / 1ps

module reset(
    input logic rst,
    input logic clk,
    output logic reset_tick
    );
    logic btn_sync;
    
    always_ff @(posedge clk) begin
        btn_sync <= rst;
        reset_tick <= btn_sync;
    end
endmodule
