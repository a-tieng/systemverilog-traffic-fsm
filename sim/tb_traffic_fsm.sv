`timescale 1ns / 1ps

module tb_traffic_fsm(

    );
    
    logic clk;
    logic second_tick;
    logic rst;
    logic pedestrian_press;
    
    logic l2, l1, l0;
    
    traffic_fsm dut (
        .clk (clk),
        .rst (rst),
        .second_tick (second_tick),
        .pedestrian_press (pedestrian_press),
        .l2 (l2),
        .l1 (l1),
        .l0 (l0)
    );
    
    always begin
        #10
        clk = !clk;
    end
    
    always begin
        repeat (4) @(negedge clk);
        
        second_tick = 1'b1;
        
        @(negedge clk);
        
        second_tick = 1'b0;
    end
    
    initial begin
        clk = 1'b0;
        rst = 1'b1;
        second_tick = 1'b0;
        pedestrian_press = 1'b0;
        
        #50
        rst = 1'b0;
        
        #1500
        pedestrian_press = 1'b1;
        #20
        pedestrian_press = 1'b0;
        
        #26000
        
        $finish;
    end
endmodule
