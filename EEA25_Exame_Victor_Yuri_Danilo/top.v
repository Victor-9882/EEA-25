// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Projeto Verilog (Exame)
// Arquivo  : top.v
// Descricao: Modulo de topo do livro (Harris & Harris, HDL Example 7.13):
//            processador MIPS + memoria de instrucoes + memoria de dados.
//            Esta e a versao usada pelo testbench da secao 7.6.3.
// =============================================================================

`ifndef TOP_V
`define TOP_V

`include "mips.v"
`include "memorias.v"

module top(input         clk, reset,
           output [31:0] writedata, dataadr,
           output        memwrite);

    wire [31:0] pc, instr, readdata;

    // Processador e memorias (versao do livro: leitura combinacional)
    mips #(.SYNC_MEM(0)) mips
               (.clk(clk), .memclk(clk), .reset(reset),
                .pc(pc), .instr(instr), .memwrite(memwrite),
                .aluout(dataadr), .writedata(writedata),
                .readdata(readdata));

    imem imem  (.a(pc[7:2]), .rd(instr));

    dmem #(.SYNC_READ(0)) dmem
               (.clk(clk), .memclk(clk), .we(memwrite),
                .a(dataadr), .wd(writedata), .rd(readdata));

endmodule

`endif // TOP_V
