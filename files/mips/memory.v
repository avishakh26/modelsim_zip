`timescale 1ns/1ns

module instr_mem #(parameter PROGRAM = "os.bin")
                 (input [31:0] adr, output [31:0] instr);
    reg [31:0] Imem [0:255];
    integer i;
    initial begin
        for (i = 0; i < 256; i = i + 1) Imem[i] = 32'd0;   // 0 = nop
        $readmemb(PROGRAM, Imem);
    end
    assign instr = Imem[adr[9:2]];
endmodule

module data_mem(input clk, input MemWrite, input MemRead,
                input [31:0] adr, input [31:0] wd, output [31:0] rd);
    reg [31:0] Dmem [0:127];
    integer i;
    initial
        for (i = 0; i < 128; i = i + 1) Dmem[i] = 32'd0;
    assign rd = MemRead ? Dmem[adr[8:2]] : 32'd0;
    always @(posedge clk)
        if (MemWrite) Dmem[adr[8:2]] <= wd;
endmodule
