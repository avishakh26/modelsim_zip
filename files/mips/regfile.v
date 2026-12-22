`timescale 1ns/1ns
module regfile(input clk, input reset, input we,
               input [4:0] ra1, input [4:0] ra2, input [4:0] wa,
               input [31:0] wd, output [31:0] rd1, output [31:0] rd2);

    reg [31:0] register [0:31];
    integer i;

    assign rd1 = register[ra1];
    assign rd2 = register[ra2];

    always @(posedge clk)
        if (reset)
            for (i = 0; i < 32; i = i + 1) register[i] <= 32'd0;
        else if (we && wa != 0)              // $0 stays 0
            register[wa] <= wd;
endmodule
