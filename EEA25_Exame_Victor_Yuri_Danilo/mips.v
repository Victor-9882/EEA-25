// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Projeto Verilog (Exame)
// Arquivo  : mips.v
// Descricao: Processador MIPS de ciclo unico (Harris & Harris, HDL Example
//            7.1): unidade de controle + datapath. As memorias de instrucoes
//            e de dados ficam fora do processador (ver top.v).
//
//   +------------+   op/funct, zero   +-----------+
//   | controller | <----------------> | datapath  | <--> imem / dmem
//   +------------+   sinais controle  +-----------+
//
// Diferenca em relacao ao livro: porta extra memclk e parametro SYNC_MEM,
// usados apenas na versao para FPGA (ver regfile.v). Na simulacao com o
// testbench do livro, SYNC_MEM = 0 e memclk nao e utilizado.
// =============================================================================

`ifndef MIPS_V
`define MIPS_V

`include "controller.v"
`include "datapath.v"

module mips #(parameter SYNC_MEM = 0)
            (input         clk, memclk, reset,
             output [31:0] pc,
             input  [31:0] instr,
             output        memwrite,
             output [31:0] aluout, writedata,
             input  [31:0] readdata);

    wire       memtoreg, alusrc, regdst, regwrite, jump, pcsrc, zero;
    wire [2:0] alucontrol;

    controller c (.op(instr[31:26]), .funct(instr[5:0]), .zero(zero),
                  .memtoreg(memtoreg), .memwrite(memwrite), .pcsrc(pcsrc),
                  .alusrc(alusrc), .regdst(regdst), .regwrite(regwrite),
                  .jump(jump), .alucontrol(alucontrol));

    datapath #(.SYNC_MEM(SYNC_MEM)) dp
                 (.clk(clk), .memclk(memclk), .reset(reset),
                  .memtoreg(memtoreg), .pcsrc(pcsrc), .alusrc(alusrc),
                  .regdst(regdst), .regwrite(regwrite), .jump(jump),
                  .alucontrol(alucontrol), .zero(zero), .pc(pc),
                  .instr(instr), .aluout(aluout), .writedata(writedata),
                  .readdata(readdata));

endmodule

`endif // MIPS_V
