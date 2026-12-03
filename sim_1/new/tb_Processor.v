`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 06:13:08 PM
// Design Name: 
// Module Name: tb_Processor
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

module tb_Processor;
    reg clk = 0, rst = 1;
    reg  [15:0] sw = 0;
    wire [15:0] led;
    wire [14:0] value = led[14:0];   // LEDs without LED15 -> the Fibonacci number

    TopLevelProcessor #(.MEMFILE("instr.mem")) dut (
        .clk(clk), .rst(rst), .sw(sw), .btns(16'd0), .led(led));

    always #500 clk = ~clk;   // 1 MHz clock

    initial begin
        // SIMULATION ONLY: shorten the 1-second delay (lui is at word 28)
        #1 dut.imem.mem[28] = 32'h000012b7;

        #2000     rst = 0;
        #10000    sw = 7;      // expect 0, 1, 1, 2, 3, 5, 8
        #50000000 sw = 0;      // LEDs off
        #10000000 sw = 4;      // expect 0, 1, 1, 2
        #20000000 sw = 0;      // LEDs off when the 4 numbers are done
        #20000000 sw = 6;      // start again: 0, 1, 1, 2, 3, 5
        #20000000 rst = 1;     // press reset mid-sequence -> LEDs off
                  sw = 0;
        #5000     rst = 0;     // release reset
        #10000000 $finish;
    end
endmodule