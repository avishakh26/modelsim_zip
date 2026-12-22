`timescale 1ns/1ns
// Small blocks from the datapath diagram

module pc_reg(input clk, input reset, input [31:0] d, output reg [31:0] q);
    always @(posedge clk)
        if (reset) q <= 32'd0;
        else       q <= d;
endmodule

module adder(input [31:0] a, input [31:0] b, output [31:0] y);
    assign y = a + b;
endmodule

module mux2 #(parameter n = 32)
            (input [n-1:0] d0, input [n-1:0] d1, input s, output [n-1:0] y);
    assign y = s ? d1 : d0;
endmodule

// zeroext = 1 for andi, ori, xori
module signext(input [15:0] a, input zeroext, output [31:0] y);
    assign y = zeroext ? {16'b0, a} : {{16{a[15]}}, a};
endmodule

module shift_left2(input [31:0] a, output [31:0] y);
    assign y = a << 2;
endmodule

module alu(input [31:0] a, input [31:0] b, input [3:0] f, input [4:0] shamt,
           output reg [31:0] y, output zero);
    always @(*)
        case (f)
            4'b0000: y = a + b;
            4'b0001: y = a - b;
            4'b0010: y = a & b;
            4'b0011: y = a | b;
            4'b0100: y = a ^ b;
            4'b0101: y = b << shamt;                              // SLL
            4'b0110: y = b >> shamt;                              // SRL
            4'b0111: y = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT
            4'b1000: y = ~(a | b);
            4'b1001: y = {b[15:0], 16'b0};                        // LUI
            default: y = 32'd0;
        endcase
    assign zero = (y == 32'd0);
endmodule
