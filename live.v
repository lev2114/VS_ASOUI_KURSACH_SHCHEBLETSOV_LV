`timescale 1ns/1ps
module live;
 reg clk=0, reset=1;
 reg [7:0] voltage;
 wire [4:0] led;
 wire halted;
 integer value, status;
 soc_top dut(clk,reset,voltage,led,halted);
 always #5 clk=~clk;
 initial begin
   $readmemb("battery.bin",dut.rom,0,23);
   @(negedge clk);
   reset=0;
   forever begin
     status=$fscanf(32'h80000000,"%d",value);
     if(status!=1 || value<0 || value>255) $finish;
     voltage=value[7:0];
     repeat(30) @(negedge clk);
     $display("LED %05b",led);
     $fflush();
   end
 end
endmodule
