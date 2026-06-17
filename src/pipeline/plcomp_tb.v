`timescale 1ns/1ns 
module plcomp_tb();
  reg   clk, rstn;
  reg [1023:0] program_file;
  integer cycle;
  integer max_cycles;
  integer program_words;

  // instantiation of plcomp
  plcomp plcomp(clk, rstn);

  task print_summary;
    begin
      $display("");
      $display("============ Pipeline CPU summary ============");
      $display("program = %0s", program_file);
      $display("cycles  = %0d", cycle);
      $display("key registers:");
      $display("x5  = %h   x6  = %h   x7  = %h   x8  = %h",
               plcomp.U_PLCPU.U_RF.rf[5], plcomp.U_PLCPU.U_RF.rf[6],
               plcomp.U_PLCPU.U_RF.rf[7], plcomp.U_PLCPU.U_RF.rf[8]);
      $display("x9  = %h   x10 = %h   x18 = %h   x19 = %h",
               plcomp.U_PLCPU.U_RF.rf[9], plcomp.U_PLCPU.U_RF.rf[10],
               plcomp.U_PLCPU.U_RF.rf[18], plcomp.U_PLCPU.U_RF.rf[19]);
      $display("x20 = %h   x21 = %h   x22 = %h   x23 = %h",
               plcomp.U_PLCPU.U_RF.rf[20], plcomp.U_PLCPU.U_RF.rf[21],
               plcomp.U_PLCPU.U_RF.rf[22], plcomp.U_PLCPU.U_RF.rf[23]);
      $display("x25 = %h   x26 = %h   x27 = %h   x28 = %h   x29 = %h",
               plcomp.U_PLCPU.U_RF.rf[25], plcomp.U_PLCPU.U_RF.rf[26],
               plcomp.U_PLCPU.U_RF.rf[27], plcomp.U_PLCPU.U_RF.rf[28],
               plcomp.U_PLCPU.U_RF.rf[29]);
      $display("data memory:");
      $display("mem[0x000] = %h   mem[0x004] = %h   mem[0x008] = %h",
               plcomp.U_DM.dmem[0], plcomp.U_DM.dmem[1], plcomp.U_DM.dmem[2]);
      $display("sort input  mem[0x180] = %h", plcomp.U_DM.dmem[96]);
      $display("sort output mem[0x184] = %h", plcomp.U_DM.dmem[97]);
      $display("==============================================");
    end
  endtask
  
  initial begin
    if (!$value$plusargs("PROGRAM=%s", program_file))
      program_file = "Test_30_Instr.dat";
    if (!$value$plusargs("MAX_CYCLES=%d", max_cycles))
      max_cycles = 800;

    $display("[PL] load program: %0s", program_file);
    if ($value$plusargs("PROGRAM_WORDS=%d", program_words))
      $readmemh(program_file, plcomp.U_imem.RAM, 0, program_words - 1);
    else
      $readmemh(program_file, plcomp.U_imem.RAM);
    if ($test$plusargs("DETAIL")) begin
      $display("cycle | IF_PC    | IF_instr | st fl FA FB | MEM w/r DM_addr  DM_wdata DM_rdata | WB we rd  data");
      $display("------+----------+----------+-------------+-------------------------------------+----------------");
    end
    clk = 0;
    rstn = 1;
    cycle = 0;
    #50 ;
    rstn = 0;
  end
  
  always begin
    #(5) clk = ~clk;
  end

  always @(posedge clk) begin
    if (!rstn) begin
      cycle = cycle + 1;
      if ($test$plusargs("DETAIL")) begin
        $display("%5d | %h | %h | %b  %b  %b %b |  %b/%b  %h %h %h |  %b  x%02d %h",
                 cycle,
                 plcomp.PC,
                 plcomp.instr,
                 plcomp.U_PLCPU.stall,
                 plcomp.U_PLCPU.flush,
                 plcomp.U_PLCPU.ForwardA,
                 plcomp.U_PLCPU.ForwardB,
                 plcomp.MemWrite,
                 plcomp.MemRead,
                 plcomp.dm_addr,
                 plcomp.dm_din,
                 plcomp.dm_dout,
                 plcomp.U_PLCPU.WB_RegWrite,
                 plcomp.U_PLCPU.WB_rd,
                 plcomp.U_PLCPU.WD);
      end
      if ($test$plusargs("TRACE")) begin
        $write("\n cycle=%d, IF_PC=%h, IF_ins=%h, ", cycle, plcomp.PC, plcomp.instr);
        if (plcomp.U_PLCPU.U_RF.RFWr && plcomp.U_PLCPU.U_RF.A3)
          $write("x%d = %h  ", plcomp.U_PLCPU.U_RF.A3, plcomp.U_PLCPU.U_RF.WD);
      end
      if (cycle >= max_cycles) begin
        if ($test$plusargs("DETAIL"))
          $display("[PL] finish after %0d cycles", cycle);
        else
          print_summary();
        $finish;
      end
    end
  end
      
endmodule
