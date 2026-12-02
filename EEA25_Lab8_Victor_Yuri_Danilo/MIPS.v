// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Laboratorio 08
// Arquivo  : MIPS.v
// Descricao: Modulo de topo que liga a Unidade de Controle da ULA a ULA.
//
//      OpALU, funct --> [ULAControl] --inputALU--> [ULA] <-- a, b
//                                                    |
//                                                    +--> outputULA
// =============================================================================

`ifndef MIPS_V
`define MIPS_V

`include "ULA.v"
`include "ULAControl.v"

module MIPS(input             clk,
            input      [0:1]  OpALU,
            input      [0:5]  funct,
            input      [0:31] a,
            input      [0:31] b,
            output     [0:31] outputULA);

    // Codigo de operacao gerado pela Unidade de Controle da ULA
    wire [0:3] inputALU;

    ULAControl ula_control (
        .clk      (clk),
        .OpALU    (OpALU),
        .funct    (funct),
        .inputALU (inputALU)
    );

    ULA ula (
        .clk       (clk),
        .inputULA  (inputALU),
        .a         (a),
        .b         (b),
        .outputULA (outputULA)
    );

endmodule

`endif // MIPS_V
