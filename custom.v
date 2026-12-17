`timescale 1ns/1ps
module custom;
  reg clk=0, reset=1;
  reg [7:0] voltage=0;
  wire [4:0] led;
  wire halted;
  integer i, count, limit, u;
  soc_top dut(clk,reset,voltage,led,halted);
  always #5 clk=~clk;
  initial begin
    if (!$value$plusargs("words=%d",count)) $fatal(1,"missing size");
    if (!$value$plusargs("voltage=%d",u)) u=0;
    voltage=u[7:0];
    for(i=0;i<256;i=i+1) dut.rom[i]=0;
    for(i=0;i<254;i=i+1) dut.ram[i]=0;
    $readmemb("program.bin",dut.rom,0,count-1);
    @(negedge clk);
    reset=0;
    for(limit=0;limit<10000 && !halted;limit=limit+1) begin
      if(limit<50 && dut.write_en && dut.addr!=254)
        $display("PC=%0d  ST %0d  A=%0d",dut.pc,dut.addr,dut.a);
      @(negedge clk);
    end
    if(!halted) $display("Stopped at 10000 cycles");
    else $display("HALT after %0d cycles",limit);
    $display("A=%0d  X=%0d  RAM[10]=%0d  LED=%05b",dut.a,dut.x,dut.ram[10],led);
    $finish;
  end
endmodule
