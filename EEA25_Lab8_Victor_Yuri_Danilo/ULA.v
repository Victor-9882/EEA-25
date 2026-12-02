// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Laboratorio 08
// Arquivo  : ULA.v
// Descricao: ULA de 32 bits do MIPS. Recebe duas palavras de 32 bits (a, b)
//            e o codigo de 4 bits gerado pela Unidade de Controle da ULA
//            (Tabela 1), devolvendo o resultado de 32 bits.
//            O resultado e registrado na borda de subida de clk.
//
// Codigos de operacao (inputULA):
//      0000 -> a AND b
//      0001 -> a OR  b
//      0010 -> a + b
//      0110 -> a - b
//      0111 -> set on less than (com sinal): 1 se a < b, senao 0
//
// Obs.: os vetores sao declarados como [0:N], ou seja, o bit 0 e o MSB.
// =============================================================================

`ifndef ULA_V
`define ULA_V

module ULA (input             clk,
            input      [0:3]  inputULA,
            input      [0:31] a,
            input      [0:31] b,
            output reg [0:31] outputULA);

    always @(posedge clk) begin
        case (inputULA)
            4'b0000: outputULA <= a & b;                                  // AND
            4'b0001: outputULA <= a | b;                                  // OR
            4'b0010: outputULA <= a + b;                                  // ADD
            4'b0110: outputULA <= a - b;                                  // SUB
            4'b0111: outputULA <= ($signed(a) < $signed(b)) ? 32'd1 : 32'd0; // SLT
            default: outputULA <= 32'bx;                                  // codigo invalido
        endcase
    end

endmodule

`endif // ULA_V
