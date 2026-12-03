`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 06:02:29 PM
// Design Name: 
// Module Name: ALU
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

module ALUControl (
    input  wire [1:0] ALUOp,
    input  wire [2:0] funct3,
    input  wire       funct7_5,
    output reg  [3:0] alu_ctrl
);
    always @(*) begin
        case (ALUOp)
            2'b00: alu_ctrl = 4'b0010; // lw, sw, jalr -> ADD
            2'b01: alu_ctrl = 4'b0110; // branches -> SUB

            2'b10: begin // Pre-existing R-type
                case (funct3)
                    3'b000: alu_ctrl = funct7_5 ? 4'b0110 : 4'b0010; // sub / add
                    3'b111: alu_ctrl = 4'b0000; // and
                    3'b110: alu_ctrl = 4'b0001; // or
                    3'b100: alu_ctrl = 4'b0011; // xor
                    3'b010: alu_ctrl = 4'b0111; // slt
                    default: alu_ctrl = 4'b0010;
                endcase
            end

            2'b11: begin // I-type ALU (Pre-existing + slli)
                case (funct3)
                    3'b000: alu_ctrl = 4'b0010; // addi
                    3'b111: alu_ctrl = 4'b0000; // andi
                    3'b110: alu_ctrl = 4'b0001; // ori
                    3'b100: alu_ctrl = 4'b0011; // xori
                    3'b010: alu_ctrl = 4'b0111; // slti
                    3'b001: alu_ctrl = 4'b0100; // slli (Extra Instruction #3)
                    default: alu_ctrl = 4'b0010;
                endcase
            end

            default: alu_ctrl = 4'b0010;
        endcase
    end
endmodule

module ALU (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [3:0]  alu_ctrl,
    output reg  [31:0] result,
    output wire        zero,
    output wire        lt_signed
);
    always @(*) begin
        case (alu_ctrl)
            4'b0000: result = a & b;                                  // AND
            4'b0001: result = a | b;                                  // OR
            4'b0010: result = a + b;                                  // ADD
            4'b0011: result = a ^ b;                                  // XOR
            4'b0100: result = a << b[4:0];                            // SLLI (Extra Instruction #3)
            4'b0110: result = a - b;                                  // SUB
            4'b0111: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT
            default: result = 32'd0;
        endcase
    end

    assign zero      = (result == 32'd0);
    assign lt_signed = ($signed(a) < $signed(b)); // Used by blt (Extra Instruction #2)
endmodule
