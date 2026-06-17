`timescale 1ns/1ns 
module sccomp_tb();
   reg    clk, rstn;
   reg  [4:0] reg_sel;
   wire [31:0] reg_data;
   reg [1023:0] program_file;
   integer cycle;
   integer max_cycles;
   integer program_words;

   // instantiation of sccomp
   sccomp sccomp(.clk(clk), .rstn(rstn), .reg_sel(reg_sel), .reg_data(reg_data));

   task print_summary;
      begin
         $display("");
         $display("========== Single-cycle CPU summary ==========");
         $display("program = %0s", program_file);
         $display("cycles  = %0d", cycle);
         $display("key registers:");
         $display("x5  = %h   x6  = %h   x7  = %h   x8  = %h",
                  sccomp.U_SCCPU.U_RF.rf[5], sccomp.U_SCCPU.U_RF.rf[6],
                  sccomp.U_SCCPU.U_RF.rf[7], sccomp.U_SCCPU.U_RF.rf[8]);
         $display("x9  = %h   x10 = %h   x18 = %h   x19 = %h",
                  sccomp.U_SCCPU.U_RF.rf[9], sccomp.U_SCCPU.U_RF.rf[10],
                  sccomp.U_SCCPU.U_RF.rf[18], sccomp.U_SCCPU.U_RF.rf[19]);
         $display("x20 = %h   x21 = %h   x22 = %h   x23 = %h",
                  sccomp.U_SCCPU.U_RF.rf[20], sccomp.U_SCCPU.U_RF.rf[21],
                  sccomp.U_SCCPU.U_RF.rf[22], sccomp.U_SCCPU.U_RF.rf[23]);
         $display("x25 = %h   x26 = %h   x27 = %h   x28 = %h   x29 = %h",
                  sccomp.U_SCCPU.U_RF.rf[25], sccomp.U_SCCPU.U_RF.rf[26],
                  sccomp.U_SCCPU.U_RF.rf[27], sccomp.U_SCCPU.U_RF.rf[28],
                  sccomp.U_SCCPU.U_RF.rf[29]);
         $display("data memory:");
         $display("mem[0x000] = %h   mem[0x004] = %h   mem[0x008] = %h",
                  sccomp.U_DM.dmem[0], sccomp.U_DM.dmem[1], sccomp.U_DM.dmem[2]);
         $display("sort input  mem[0x180] = %h", sccomp.U_DM.dmem[96]);
         $display("sort output mem[0x184] = %h", sccomp.U_DM.dmem[97]);
         $display("==============================================");
      end
   endtask

   initial begin
      if (!$value$plusargs("PROGRAM=%s", program_file))
         program_file = "Test_30_Instr.dat";
      if (!$value$plusargs("MAX_CYCLES=%d", max_cycles))
         max_cycles = 500;

      $display("[SC] load program: %0s", program_file);
      if ($value$plusargs("PROGRAM_WORDS=%d", program_words))
         $readmemh(program_file, sccomp.U_imem.RAM, 0, program_words - 1);
      else
         $readmemh(program_file, sccomp.U_imem.RAM);
      if ($test$plusargs("DETAIL")) begin
         $display("cycle | PC       | instr    | RegWrite rd  WD       | MemWrite DM_addr  DM_wdata DM_rdata");
         $display("------+----------+----------+------------------------+-----------------------------------");
      end

      clk = 1;
      rstn = 1;
      cycle = 0;
      #10 ;
      rstn = 0;
      reg_sel = 7;
   end
   
   always begin
      #(5) clk = ~clk;
   end

   always @(posedge clk) begin
      if (!rstn) begin
         cycle = cycle + 1;
         if ($test$plusargs("DETAIL")) begin
            $display("%5d | %h | %h |    %b     x%02d %h |    %b     %h %h %h",
                     cycle,
                     sccomp.PC,
                     sccomp.instr,
                     sccomp.U_SCCPU.RegWrite,
                     sccomp.U_SCCPU.rd,
                     sccomp.U_SCCPU.WD,
                     sccomp.MemWrite,
                     sccomp.dm_addr,
                     sccomp.dm_din,
                     sccomp.dm_dout);
         end
         if (cycle >= max_cycles) begin
            if ($test$plusargs("DETAIL"))
               $display("[SC] finish after %0d cycles", cycle);
            else
               print_summary();
            $finish;
         end
      end
   end
   
endmodule
