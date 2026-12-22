`timescale 1ns/1ns
// Top level: wired in the same way as the datapath diagram
module MIPS_SCP #(parameter PROGRAM = "os.bin") (input clk, input reset);

    wire [31:0] PC, PCPlus4, PCNext, Instr;
    wire [31:0] ReadData1, ReadData2, WriteData, MemData, ALUResult, ALUIn2;
    wire [31:0] ExtImm, ShiftedImm, BranchTarget, AfterBranch, AfterJump;
    wire [31:0] MemOrALU;
    wire [4:0]  DstReg, WriteReg;
    wire [3:0]  ALUCtl;
    wire [2:0]  ALUOp;
    wire RegDst, Jump, Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite;
    wire Link, BranchNE, BranchGEZ, ZeroExt, JumpReg, Zero, PCSrc;

    // ---- Fetch ----
    pc_reg PCreg(clk, reset, PCNext, PC);
    instr_mem #(PROGRAM) imem(PC, Instr);
    adder add4(PC, 32'd4, PCPlus4);

    // ---- Control ----
    control ctrl(Instr[31:26], RegDst, Jump, Branch, MemRead, MemtoReg,
                 MemWrite, ALUSrc, RegWrite, Link, BranchNE, BranchGEZ,
                 ZeroExt, ALUOp);
    alu_control aluctrl(ALUOp, Instr[5:0], ALUCtl, JumpReg);

    // ---- Registers ----
    mux2 #(5) regdstmux(Instr[20:16], Instr[15:11], RegDst, DstReg);
    mux2 #(5) linkregmux(DstReg, 5'd31, Link, WriteReg);        // JAL -> $ra
    regfile RF(clk, reset, RegWrite & ~JumpReg, Instr[25:21], Instr[20:16],
               WriteReg, WriteData, ReadData1, ReadData2);

    // ---- Execute ----
    signext sext(Instr[15:0], ZeroExt, ExtImm);
    mux2 alusrcmux(ReadData2, ExtImm, ALUSrc, ALUIn2);
    alu mainalu(ReadData1, ALUIn2, ALUCtl, Instr[10:6], ALUResult, Zero);

    // ---- Memory and write back ----
    data_mem dmem(clk, MemWrite & ~reset, MemRead, ALUResult, ReadData2, MemData);
    mux2 memtoregmux(ALUResult, MemData, MemtoReg, MemOrALU);
    mux2 linkdatamux(MemOrALU, PCPlus4, Link, WriteData);       // JAL saves PC+4

    // ---- Next PC ----
    shift_left2 sl2(ExtImm, ShiftedImm);
    adder addbranch(PCPlus4, ShiftedImm, BranchTarget);
    assign PCSrc = Branch & (BranchGEZ ? ~ReadData1[31] : (Zero ^ BranchNE));
    mux2 branchmux(PCPlus4, BranchTarget, PCSrc, AfterBranch);
    mux2 jumpmux(AfterBranch, {PCPlus4[31:28], Instr[25:0], 2'b00}, Jump, AfterJump);
    mux2 jrmux(AfterJump, ReadData1, JumpReg, PCNext);          // JR
endmodule
