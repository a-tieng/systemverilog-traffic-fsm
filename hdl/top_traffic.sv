`timescale 1ns / 1ps

module top_traffic(
    input logic clk,
    input logic rst,
    input logic btn,
    output logic led1_r,
    output logic led1_g,
    output logic led1_b,
    output logic led0_r,
    output logic led0_g,
    output logic led0_b
    );
    
    logic reset_wire;
    logic pedestrian_wire;
    logic tick_wire;
    
    logic fsm_l2;
    logic fsm_l1;
    logic fsm_l0;
    
    assign led0_r = fsm_l1;
    assign led0_g = fsm_l0;
    assign led0_b = 1'b0;
    
    assign led1_r = !fsm_l2;
    assign led1_g = fsm_l2;
    assign led1_b = 1'b0;
    
    reset reset_inst (
        .clk (clk),
        .rst (rst),
        .reset_tick (reset_wire)
    );
    
    button btn_inst (
        .clk (clk),
        .btn (btn),
        .pedestrian_press (pedestrian_wire)
    );
    
    timer timer_inst (
        .clk (clk),
        .second_tick (tick_wire)
    );
    
    traffic_fsm traffic_inst (
        .clk (clk),
        .second_tick (tick_wire),
        .rst (reset_wire),
        .pedestrian_press (pedestrian_wire),
        .l2 (fsm_l2),
        .l1 (fsm_l1),
        .l0 (fsm_l0)
    );
endmodule
