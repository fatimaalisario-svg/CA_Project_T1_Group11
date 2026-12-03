`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2026 06:04:52 PM
// Design Name: 
// Module Name: TopLevelProcessor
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

module TopLevelProcessor #(
    parameter MEMFILE = "instr.mem"
)(
    input  wire        clk,
    input  wire        rst,
    input  wire [15:0] sw,
    input  wire [15:0] btns,
    output reg  [15:0] led
);
    // Program Counter & Next-PC Wires
    reg  [31:0] pc;
    wire [31:0] pc_plus4;
    wire [31:0] branch_target;
    wire [31:0] jalr_target;
    reg  [31:0] pc_next;

    // Instruction & Control Signals
    wire [31:0] instr;
    wire [31:0] imm;
    wire        Branch, Jump, JumpReg, MemRead, MemWrite, ALUSrc, RegWrite;
    wire [1:0]  ResultSrc, ALUOp;
    wire [3:0]  alu_ctrl;

    // Register File & ALU Signals
    wire [31:0] read_data1, read_data2;
    wire [31:0] alu_b, alu_result;
    wire        zero, lt_signed;

    // Memory & MMIO Signals
    wire [31:0] mem_read_data;
    wire [31:0] final_read_data;
    reg  [31:0] write_back_data;

    // ------------------------------------------------------------------------
    // 1. FETCH STAGE
    // ------------------------------------------------------------------------
    assign pc_plus4      = pc + 32'd4;
    assign branch_target = pc + imm;
    assign jalr_target   = {alu_result[31:1], 1'b0}; // (rs1 + imm) with LSB cleared

    // Branch condition check: beq (000), bne (001), blt (100)
    reg branch_taken;
    always @(*) begin
        if (Branch) begin
            case (instr[14:12])
                3'b000:  branch_taken = zero;       // beq
                3'b001:  branch_taken = ~zero;      // bne
                3'b100:  branch_taken = lt_signed;  // blt (Extra Instruction #2)
                default: branch_taken = 1'b0;
            endcase
        end else begin
            branch_taken = 1'b0;
        end
    end

    // Next PC Mux
    always @(*) begin
        if (JumpReg)
            pc_next = jalr_target;
        else if (Jump || branch_taken)
            pc_next = branch_target;
        else
            pc_next = pc_plus4;
    end

    // PC Register
    always @(posedge clk) begin
        if (rst)
            pc <= 32'd0;
        else
            pc <= pc_next;
    end

    InstructionMemory #(.MEMFILE(MEMFILE)) imem (
        .addr(pc),
        .instr(instr)
    );

    // ------------------------------------------------------------------------
    // 2. DECODE STAGE
    // ------------------------------------------------------------------------
    ControlUnit ctrl (
        .opcode(instr[6:0]),
        .Branch(Branch),
        .Jump(Jump),
        .JumpReg(JumpReg),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .ALUSrc(ALUSrc),
        .RegWrite(RegWrite),
        .ResultSrc(ResultSrc),
        .ALUOp(ALUOp)
    );

    ALUControl alu_ctrl_unit (
        .ALUOp(ALUOp),
        .funct3(instr[14:12]),
        .funct7_5(instr[30]),
        .alu_ctrl(alu_ctrl)
    );

    RegisterFile rf (
        .clk(clk),
        .rst(rst),
        .RegWrite(RegWrite),
        .read_reg1(instr[19:15]),
        .read_reg2(instr[24:20]),
        .write_reg(instr[11:7]),
        .write_data(write_back_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    ImmGen ig (
        .instr(instr),
        .imm(imm)
    );

    // ------------------------------------------------------------------------
    // 3. EXECUTE STAGE
    // ------------------------------------------------------------------------
    assign alu_b = ALUSrc ? imm : read_data2;

    ALU alu (
        .a(read_data1),
        .b(alu_b),
        .alu_ctrl(alu_ctrl),
        .result(alu_result),
        .zero(zero),
        .lt_signed(lt_signed)
    );

    // ------------------------------------------------------------------------
    // 4. MEMORY & MMIO ADDRESS DECODER
    //    0..511   : Data Memory (RAM / Stack)
    //    512..767 : LEDs (Write)
    //    768      : Switches (Read)
    //    772      : Buttons (Read)
    // ------------------------------------------------------------------------
    wire is_dmem = (alu_result[31:9] == 23'd0);
    wire is_led  = (alu_result >= 32'd512 && alu_result < 32'd768);
    wire is_sw   = (alu_result == 32'd768);
    wire is_btns = (alu_result == 32'd772);

    DataMemory dmem (
        .clk(clk),
        .MemRead(MemRead & is_dmem),
        .MemWrite(MemWrite & is_dmem),
        .address(alu_result),
        .write_data(read_data2),
        .read_data(mem_read_data)
    );

    // LED Output Register
    always @(posedge clk) begin
        if (rst)
            led <= 16'd0;
        else if (MemWrite && is_led)
            led <= read_data2[15:0];
    end

    // Read Data Mux (Data Memory vs. Switches vs. Buttons)
    assign final_read_data = is_sw   ? {16'd0, sw}   :
                             is_btns ? {16'd0, btns} :
                                       mem_read_data;

    // ------------------------------------------------------------------------
    // 5. WRITE-BACK STAGE
    // ------------------------------------------------------------------------
    always @(*) begin
        case (ResultSrc)
            2'b00:   write_back_data = alu_result;       // ALU result
            2'b01:   write_back_data = final_read_data;  // Memory or MMIO read
            2'b10:   write_back_data = pc_plus4;         // jal / jalr return address
            2'b11:   write_back_data = imm;              // lui (Extra Instruction #1)
            default: write_back_data = alu_result;
        endcase
    end

endmodule
