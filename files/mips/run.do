# In ModelSim:  cd to this folder, then type:  do run.do
vlib work
vlog components.v control.v regfile.v memory.v MIPS_SCP.v MIPS_SCP_tb.v
# change os.bin to test.bin to run the instruction test
vsim -voptargs=+acc -gPROGRAM=os.bin work.MIPS_SCP_tb
add wave -radix unsigned /MIPS_SCP_tb/clk /MIPS_SCP_tb/reset /MIPS_SCP_tb/uut/PC
add wave -radix hex /MIPS_SCP_tb/uut/Instr
add wave -radix decimal /MIPS_SCP_tb/uut/ALUResult /MIPS_SCP_tb/uut/WriteData
add wave /MIPS_SCP_tb/uut/RegWrite /MIPS_SCP_tb/uut/MemWrite /MIPS_SCP_tb/uut/Jump /MIPS_SCP_tb/uut/Link /MIPS_SCP_tb/uut/JumpReg
run -all
