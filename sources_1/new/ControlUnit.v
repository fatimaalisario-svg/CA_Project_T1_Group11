`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 06:03:40 PM
// Design Name: 
// Module Name: ControlUnit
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


module ControlUnit (
    input  wire [6:0] opcode,
    output reg        Branch,
    output reg        Jump,
    output reg        JumpReg,
    output reg        MemRead,
    output reg        MemWrite,
    output reg        ALUSrc,
    output reg        RegWrite,
    output reg  [1:0] ResultSrc, // 00=ALU, 01=Mem/IO, 10=PC+4 (jal/jalr), 11=Imm (lui)
    output reg  [1:0] ALUOp
);
    always @(*) begin
        Branch    = 1'b0;
        Jump      = 1'b0;
        JumpReg   = 1'b0;
        MemRead   = 1'b0;
        MemWrite  = 1'b0;
        ALUSrc    = 1'b0;
        RegWrite  = 1'b0;
        ResultSrc = 2'b00;
        ALUOp     = 2'b00;

        case (opcode)
            7'b0110011: begin // R-type
                RegWrite = 1'b1;
                ALUOp    = 2'b10;
            end
            7'b0010011: begin // I-type ALU (includes slli)
                RegWrite = 1'b1;
                ALUSrc   = 1'b1;
                ALUOp    = 2'b11;
            end
            7'b0000011: begin // lw
                RegWrite  = 1'b1;
                ALUSrc    = 1'b1;
                MemRead   = 1'b1;
                ResultSrc = 2'b01;
            end
            7'b0100011: begin // sw
                ALUSrc   = 1'b1;
                MemWrite = 1'b1;
            end
            7'b1100011: begin // Branch (beq, bne, blt)
                Branch = 1'b1;
                ALUOp  = 2'b01;
            end
            7'b0110111: begin // lui (Extra Instruction #1)
                RegWrite  = 1'b1;
                ResultSrc = 2'b11;
            end
            7'b1101111: begin // jal
                RegWrite  = 1'b1;
                Jump      = 1'b1;
                ResultSrc = 2'b10;
            end
            7'b1100111: begin // jalr
                RegWrite  = 1'b1;
                JumpReg   = 1'b1;
                ALUSrc    = 1'b1;
                ResultSrc = 2'b10;
            end
            default: ;
        endcase
    end
endmodule

module DataMemory (
    input  wire        clk,
    input  wire        MemRead,
    input  wire        MemWrite,
    input  wire [31:0] address,
    input  wire [31:0] write_data,
    output wire [31:0] read_data
);
    reg [31:0] mem [0:127]; // 128 words = 512 bytes (addresses 0..508)
    integer i;

    initial begin
        for (i = 0; i < 128; i = i + 1) begin
            mem[i] = 32'd0;
        end
    end

    always @(posedge clk) begin
        if (MemWrite) begin
            mem[address[8:2]] <= write_data;
        end
    end

    assign read_data = MemRead ? mem[address[8:2]] : 32'd0;
endmodule
