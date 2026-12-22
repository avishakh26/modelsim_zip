`timescale 1ns/1ns
module MIPS_SCP_tb;
    parameter PROGRAM = "os.bin";
    reg clk, reset;
    integer i, cycles;

    MIPS_SCP #(PROGRAM) uut(.clk(clk), .reset(reset));

    always #50 clk = ~clk;

    initial begin
        clk = 0; reset = 1; cycles = 0;
        #120 reset = 0;
    end

    // stop when the program reaches "done: j done"
    always @(negedge clk)
        if (!reset) begin
            cycles = cycles + 1;
            if (uut.PCNext == uut.PC || cycles == 2000) begin
                $display("Finished after %0d cycles, PC = %0d", cycles, uut.PC);
                $display("--- Registers ---");
                for (i = 0; i < 32; i = i + 1)
                    $display("$%0d = %0d", i, $signed(uut.RF.register[i]));
                $display("--- Data memory ---");
                for (i = 0; i < 13; i = i + 1)
                    $display("Dmem[%0d] = %0d", i, $signed(uut.dmem.Dmem[i]));
                $writememh("regfile_out.txt", uut.RF.register);
                $writememh("datamem_out.txt", uut.dmem.Dmem);
                $stop;
            end
        end
endmodule
