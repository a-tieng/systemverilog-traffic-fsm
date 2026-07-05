`timescale 1ns / 1ps

module timer(
    input logic clk,
    output logic second_tick
    );
    logic [26:0] counter = 27'd0;
        
    always_ff @(posedge clk) begin
        if (counter == 27'd99_999_999) begin
            counter <= 27'd0;
            second_tick <= 1'b1;
        end else begin
            counter <= counter + 1'b1;
            second_tick <= 1'b0;
        end
    end
endmodule
