// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Projeto Verilog (Exame)
// Arquivo  : datapath.v
// Descricao: Datapath do MIPS ciclo unico (Harris & Harris, HDL Example 7.5,
//            Figura 7.14 - datapath completo com suporte a j e addi).
//
//   Logica do proximo PC:
//     pcplus4  = PC + 4
//     pcbranch = pcplus4 + (SignImm << 2)                      (beq)
//     pcjump   = {pcplus4[31:28], instr[25:0], 2'b00}          (j)
//     pcnext   = jump ? pcjump : (pcsrc ? pcbranch : pcplus4)
//
//   Banco de registradores:
//     leitura rs = instr[25:21], rt = instr[20:16]
//     escrita em rt (lw/addi) ou rd = instr[15:11] (tipo R), conforme RegDst
//
//   ULA: SrcA = rs; SrcB = rt (tipo R/beq) ou SignImm (lw/sw/addi)
//   Result = ALUResult ou ReadData (lw), conforme MemtoReg
// =============================================================================

`ifndef DATAPATH_V
`define DATAPATH_V

`include "componentes.v"
`include "regfile.v"
`include "alu.v"

module datapath #(parameter SYNC_MEM = 0)
                (input         clk, memclk, reset,
                 input         memtoreg, pcsrc,
                 input         alusrc, regdst,
                 input         regwrite, jump,
                 input  [2:0]  alucontrol,
                 output        zero,
                 output [31:0] pc,
                 input  [31:0] instr,
                 output [31:0] aluout, writedata,
                 input  [31:0] readdata);

    wire [4:0]  writereg;
    wire [31:0] pcnext, pcnextbr, pcplus4, pcbranch;
    wire [31:0] signimm, signimmsh;
    wire [31:0] srca, srcb;
    wire [31:0] result;

    // ---------------------------------------------------------------- PC
    flopr #(32) pcreg  (.clk(clk), .reset(reset), .d(pcnext), .q(pc));
    adder       pcadd1 (.a(pc), .b(32'd4), .y(pcplus4));
    sl2         immsh  (.a(signimm), .y(signimmsh));
    adder       pcadd2 (.a(pcplus4), .b(signimmsh), .y(pcbranch));
    mux2 #(32)  pcbrmux(.d0(pcplus4), .d1(pcbranch), .s(pcsrc), .y(pcnextbr));
    mux2 #(32)  pcmux  (.d0(pcnextbr),
                        .d1({pcplus4[31:28], instr[25:0], 2'b00}),
                        .s(jump), .y(pcnext));

    // ------------------------------------------------ banco de registradores
    regfile #(.SYNC_READ(SYNC_MEM)) rf
                       (.clk(clk), .memclk(memclk), .we3(regwrite),
                        .ra1(instr[25:21]), .ra2(instr[20:16]),
                        .wa3(writereg), .wd3(result),
                        .rd1(srca), .rd2(writedata));
    mux2 #(5)   wrmux  (.d0(instr[20:16]), .d1(instr[15:11]),
                        .s(regdst), .y(writereg));
    mux2 #(32)  resmux (.d0(aluout), .d1(readdata), .s(memtoreg), .y(result));
    signext     se     (.a(instr[15:0]), .y(signimm));

    // ---------------------------------------------------------------- ULA
    mux2 #(32)  srcbmux(.d0(writedata), .d1(signimm), .s(alusrc), .y(srcb));
    alu         alu    (.a(srca), .b(srcb), .alucontrol(alucontrol),
                        .result(aluout), .zero(zero));

endmodule

`endif // DATAPATH_V
