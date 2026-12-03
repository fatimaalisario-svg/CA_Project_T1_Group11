`timescale 1ns / 1ps

module FPGA_Top (
    input  wire        clk,   // 100 MHz Basys 3 board clock
    input  wire        btnC,  // Reset button (center)
    input  wire [15:0] sw,    // 16 slide switches
    output wire [15:0] led    // 16 LEDs
);
    wire cpu_clk;

    // Divide 100 MHz board clock down to 1 MHz processor clock
    ClockDivider clk_div (
        .clk_in(clk),
        .rst(1'b0),           // clock always runs
        .clk_out(cpu_clk)
    );

    // RISC-V processor
    TopLevelProcessor #(.MEMFILE("instr.mem")) cpu (
        .clk(cpu_clk),
        .rst(btnC),           // btnC = reset
        .sw(sw),
        .btns(16'd0),         // buttons not used by the program
        .led(led)
    );

endmodule