`timescale 1ns/1ns

// Main control: looks at Instruction[31:26]
module control(input [5:0] opcode,
    output reg RegDst, Jump, Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite,
    output reg Link, BranchNE, BranchGEZ, ZeroExt,   // extra to the diagram
    output reg [2:0] ALUOp);

    always @(*) begin
        // default = do nothing
        {RegDst, Jump, Branch, MemRead, MemtoReg, MemWrite, ALUSrc, RegWrite} = 8'b0;
        {Link, BranchNE, BranchGEZ, ZeroExt} = 4'b0;
        ALUOp = 3'b000;                                   // add
        case (opcode)
            6'b000000: begin RegDst=1; RegWrite=1; ALUOp=3'b010; end       // R-type
            6'b100011: begin ALUSrc=1; MemRead=1; MemtoReg=1; RegWrite=1; end // lw
            6'b101011: begin ALUSrc=1; MemWrite=1; end                     // sw
            6'b000100: begin Branch=1; ALUOp=3'b001; end                   // beq
            6'b000101: begin Branch=1; BranchNE=1; ALUOp=3'b001; end       // bne
            6'b000001: begin Branch=1; BranchGEZ=1; end                    // bgez
            6'b000010: begin Jump=1; end                                   // j
            6'b000011: begin Jump=1; Link=1; RegWrite=1; end               // jal
            6'b001000,
            6'b001001: begin ALUSrc=1; RegWrite=1; end                     // addi, addiu
            6'b001100: begin ALUSrc=1; RegWrite=1; ZeroExt=1; ALUOp=3'b011; end // andi
            6'b001101: begin ALUSrc=1; RegWrite=1; ZeroExt=1; ALUOp=3'b100; end // ori
            6'b001110: begin ALUSrc=1; RegWrite=1; ZeroExt=1; ALUOp=3'b101; end // xori
            6'b001010: begin ALUSrc=1; RegWrite=1; ALUOp=3'b110; end       // slti
            6'b001111: begin ALUSrc=1; RegWrite=1; ALUOp=3'b111; end       // lui
            default: ;
        endcase
    end
endmodule

// ALU control: ALUOp + Instruction[5:0]
module alu_control(input [2:0] ALUOp, input [5:0] funct,
                   output reg [3:0] ALUCtl, output JumpReg);

    assign JumpReg = (ALUOp == 3'b010) && (funct == 6'b001000);   // jr

    always @(*)
        case (ALUOp)
            3'b000: ALUCtl = 4'b0000;
            3'b001: ALUCtl = 4'b0001;
            3'b011: ALUCtl = 4'b0010;
            3'b100: ALUCtl = 4'b0011;
            3'b101: ALUCtl = 4'b0100;
            3'b110: ALUCtl = 4'b0111;
            3'b111: ALUCtl = 4'b1001;
            default:                                   // R-type
                case (funct)
                    6'b100000, 6'b100001: ALUCtl = 4'b0000;  // add, addu
                    6'b100010, 6'b100011: ALUCtl = 4'b0001;  // sub, subu
                    6'b100100: ALUCtl = 4'b0010;
                    6'b100101: ALUCtl = 4'b0011;
                    6'b100110: ALUCtl = 4'b0100;
                    6'b100111: ALUCtl = 4'b1000;
                    6'b000000: ALUCtl = 4'b0101;             // sll
                    6'b000010: ALUCtl = 4'b0110;             // srl
                    6'b101010: ALUCtl = 4'b0111;             // slt
                    default:   ALUCtl = 4'b0000;
                endcase
        endcase
endmodule
