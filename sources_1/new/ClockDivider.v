`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 05:57:13 PM
// Design Name: 
// Module Name: ClockDivider
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module ClockDivider (
    input  wire clk_in,   // 100 MHz Basys 3 clock
    input  wire rst,
    output reg  clk_out   // 1 MHz processor clock
);
    reg [5:0] count;

    always @(posedge clk_in) begin
        if (rst) begin
            count   <= 6'd0;
            clk_out <= 1'b0;
        end else begin
            if (count == 6'd49) begin
                count   <= 6'd0;
                clk_out <= ~clk_out;
            end else begin
                count <= count + 6'd1;
            end
        end
    end
endmodule