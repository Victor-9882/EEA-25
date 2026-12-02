// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Laboratorio 06 - Parte 01
// Arquivo : mux_4_1_logic.v
// Descricao: Multiplexador 4:1 de 4 bits implementado com logica combinacional
//            pura (soma de produtos), conforme a Figura 1 do roteiro.
//
// Tabela de selecao:
//      s[1] s[0] | y
//      ----------+----
//        0    0  | i0
//        0    1  | i1
//        1    0  | i2
//        1    1  | i3
// =============================================================================

// Guarda de inclusao: evita "module redefinition" caso o arquivo seja
// incluido (`include) por mais de um arquivo na mesma compilacao.
`ifndef MUX_4_1_LOGIC_V
`define MUX_4_1_LOGIC_V

module mux_4_1_logic (
    // Entradas
    input  [3:0] i0, i1, i2, i3,   // quatro canais de dados de 4 bits cada
    input  [1:0] s,                // sinal de selecao (2 bits -> 4 canais)

    // Saida
    output [3:0] y                 // canal selecionado
);

    // Cada bit da saida e uma soma de produtos (OR de ANDs):
    // cada termo AND combina o bit do canal com o "mintermo" da selecao
    // que o habilita. Apenas um mintermo e verdadeiro por vez, entao apenas
    // o bit do canal selecionado chega a saida.

    // Bit 3 da saida
    assign y[3] = i0[3] & ~s[0] & ~s[1] |   // s = 00 -> i0
                  i1[3] &  s[0] & ~s[1] |   // s = 01 -> i1
                  i2[3] & ~s[0] &  s[1] |   // s = 10 -> i2
                  i3[3] &  s[0] &  s[1];    // s = 11 -> i3

    // Bit 2 da saida (mesma logica, bit 2 de cada canal)
    assign y[2] = i0[2] & ~s[0] & ~s[1] |
                  i1[2] &  s[0] & ~s[1] |
                  i2[2] & ~s[0] &  s[1] |
                  i3[2] &  s[0] &  s[1];

    // Bit 1 da saida
    assign y[1] = i0[1] & ~s[0] & ~s[1] |
                  i1[1] &  s[0] & ~s[1] |
                  i2[1] & ~s[0] &  s[1] |
                  i3[1] &  s[0] &  s[1];

    // Bit 0 da saida
    assign y[0] = i0[0] & ~s[0] & ~s[1] |
                  i1[0] &  s[0] & ~s[1] |
                  i2[0] & ~s[0] &  s[1] |
                  i3[0] &  s[0] &  s[1];

endmodule

`endif // MUX_4_1_LOGIC_V
