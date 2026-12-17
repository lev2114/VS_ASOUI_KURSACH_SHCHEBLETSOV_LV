`timescale 1ns/1ps
// One instruction per rising edge. A is the accumulator, X the index.
module soc_fpga(input clk, reset, input [7:0] voltage,
               input prog_we, prog_ram, input [7:0] prog_addr,
               input [15:0] prog_data,
               output reg [4:0] led, output reg halted,
               output [15:0] result);
  reg [15:0] rom[0:255], ram[0:253];
  reg [15:0] a;
  reg [7:0] pc, x;
  reg lt;
  assign result = a;
  wire [15:0] ir = rom[pc];
  wire [7:0] op = ir[15:8], arg = ir[7:0];
  wire indexed = op==3 || op==4;
  wire [7:0] addr = indexed ? arg+x : arg;
  // Memory mapped input and LED readback
  wire [15:0] data = addr==254 ? {8'b0,voltage} :
                     addr==255 ? {11'b0,led} : ram[addr];
  wire [15:0] product = a*data;
  wire [15:0] sum = a+data;
  wire write_en = !reset && !halted && op==5;
  always @(posedge clk) begin
    if(reset) begin
      pc<=0; x<=0; a<=0; lt<=0; led<=0; halted<=0;
      if (prog_we) begin
        if (!prog_ram) rom[prog_addr] <= prog_data;
        else if (prog_addr < 254) ram[prog_addr] <= prog_data;
      end
    end else if(!halted) begin
      pc<=pc+1'b1;
      case(op)
        1: a<={8'b0,arg};                  // LDI
        2: a<=data;                        // LD
        3: a<=data;                        // LDX
        4: a<=product;                     // MULX
        5: if(addr<254) ram[addr]<=a;      // ST
           else if(addr==255) led<=a[4:0];
        6: a<=sum;                         // ADD
        7: x<=x+1'b1;                      // INCX
        8: lt<=x<arg;                      // CMPX
        9: lt<=a<{8'b0,arg};               // CMP
       10: if(lt) pc<=arg;                 // BLT
       11: pc<=arg;                        // JMP
       default: halted<=1;                 // HALT or invalid opcode
      endcase
    end
  end
endmodule
