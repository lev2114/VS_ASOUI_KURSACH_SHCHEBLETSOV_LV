`timescale 1ns/1ps
module tb_fpga;
reg clk=0, reset=1, prog_we=0, prog_ram=0;
reg [7:0] voltage=0, prog_addr=0;
reg [15:0] prog_data=0;
wire [4:0] led;
wire halted;
wire [15:0] result;
soc_fpga dut(clk,reset,voltage,prog_we,prog_ram,prog_addr,prog_data,led,halted,result);
always #5 clk=~clk;
reg [15:0] dot[0:9], vectors[0:9], battery[0:23];
integer i,k,cycles,expected;
task load_word(input bank,input [7:0] addr,input [15:0] value);
begin
  @(negedge clk); prog_we=1; prog_ram=bank; prog_addr=addr; prog_data=value;
  @(negedge clk); prog_we=0;
end
endtask
initial begin
  $readmemb("dot.bin",dot); $readmemb("vectors.bin",vectors); $readmemb("battery.bin",battery);
  for(i=0;i<10;i=i+1) begin load_word(0,i,dot[i]); load_word(1,i,vectors[i]); end
  reset=0;
  repeat(38) @(negedge clk);
  if(halted!==1 || result!==16'd35 || dut.ram[10]!==16'd35) $fatal(1,"FPGA DOT failed");
  $display("FPGA DOT PASS");
  reset=1;
  for(i=0;i<24;i=i+1) load_word(0,i,battery[i]);
  reset=0;
  for(k=0;k<=256;k=k+1) begin
    voltage=k[7:0]; expected=voltage<32?1:voltage<34?3:voltage<36?7:voltage<38?15:31;
    cycles=0;
    while(!(dut.write_en && dut.addr==255) && cycles<16) begin @(negedge clk); cycles=cycles+1; end
    @(negedge clk);
    if(cycles==16 || halted!==0 || led!==expected[4:0]) $fatal(1,"FPGA BATTERY failed");
  end
  $display("FPGA BATTERY 257 PASS"); $finish;
end
endmodule
