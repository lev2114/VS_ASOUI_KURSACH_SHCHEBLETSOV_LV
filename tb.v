`timescale 1ns/1ps
module tb;
  reg clk=0, reset=1;
  reg [7:0] voltage=0;
  wire [4:0] led;
  wire halted;
  soc_top dut(clk,reset,voltage,led,halted);
  always #5 clk=~clk;
  integer i,j,k,expected,cycles;
  initial begin
    $dumpfile("trace.vcd");
    $dumpvars(0,tb);
    $readmemb("dot.bin",dut.rom,0,9);
    for(j=0;j<3;j=j+1) begin
      @(negedge clk);
      expected=0;
      if(j==0) $readmemb("vectors.bin",dut.ram,0,9);
      for(i=0;i<5;i=i+1) begin
        if(j!=0) begin
          dut.ram[i]=j==1 ? 0 : 255;
          dut.ram[i+5]=255;
        end
        expected=expected+dut.ram[i]*dut.ram[i+5];
      end
      reset=0;
      repeat(38) @(negedge clk);
      if(halted!==1 || dut.ram[10]!==expected[15:0])
        $fatal(1,"dot failed");
      $display("DOT %0d result=%0d PASS",j,dut.ram[10]);
      reset=1;
    end
    @(negedge clk);
    $readmemb("battery.bin",dut.rom,0,23);
    reset=0;
    // Wait for a fresh write for every input, including equal masks.
    for(k=0;k<=256;k=k+1) begin
      voltage=k[7:0];
      expected=voltage<32 ? 1 : voltage<34 ? 3 :
               voltage<36 ? 7 : voltage<38 ? 15 : 31;
      cycles=0;
      while(!(dut.write_en && dut.addr==255) && cycles<16) begin
        @(negedge clk);
        cycles=cycles+1;
      end
      @(negedge clk);
      if(cycles==16 || halted!==0 || led!==expected[4:0])
        $fatal(1,"battery failed at %d",voltage);
      if(k>=31 && k<=38) $display("U=%d LED=%b",voltage,led);
    end
    $display("BATTERY 257 PASS");
    $finish;
  end
endmodule
