// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Laboratorio 06 - Parte 02
// Arquivo : mux_8_1_logic.v
// Descricao: Multiplexador 8:1 de 4 bits, adaptado do MUX 4:1 da Figura 1.
//            Mesma tecnica (soma de produtos), mas agora a selecao tem
//            3 bits, entao cada termo AND usa os 3 bits de s.
//
// Tabela de selecao:
//      s[2] s[1] s[0] | y
//      ---------------+----
//        0    0    0  | i0
//        0    0    1  | i1
//        0    1    0  | i2
//        0    1    1  | i3
//        1    0    0  | i4
//        1    0    1  | i5
//        1    1    0  | i6
//        1    1    1  | i7
// =============================================================================

// Guarda de inclusao: a ALU faz `include deste arquivo e o testbench do MUX
// tambem; a guarda impede que o modulo seja definido duas vezes.
`ifndef MUX_8_1_LOGIC_V
`define MUX_8_1_LOGIC_V

module mux_8_1_logic (
    // Entradas
    input  [3:0] i0, i1, i2, i3, i4, i5, i6, i7,  // 8 canais de 4 bits
    input  [2:0] s,                               // selecao (3 bits -> 8 canais)

    // Saida
    output [3:0] y                                // canal selecionado
);

    // Cada bit da saida e o OR de 8 termos AND. Cada termo habilita um canal
    // somente quando s assume o codigo binario daquele canal (mintermo).

    // Bit 3 da saida
    assign y[3] = i0[3] & ~s[0] & ~s[1] & ~s[2] |   // s = 000 -> i0
                  i1[3] &  s[0] & ~s[1] & ~s[2] |   // s = 001 -> i1
                  i2[3] & ~s[0] &  s[1] & ~s[2] |   // s = 010 -> i2
                  i3[3] &  s[0] &  s[1] & ~s[2] |   // s = 011 -> i3
                  i4[3] & ~s[0] & ~s[1] &  s[2] |   // s = 100 -> i4
                  i5[3] &  s[0] & ~s[1] &  s[2] |   // s = 101 -> i5
                  i6[3] & ~s[0] &  s[1] &  s[2] |   // s = 110 -> i6
                  i7[3] &  s[0] &  s[1] &  s[2];    // s = 111 -> i7

    // Bit 2 da saida (mesma logica, bit 2 de cada canal)
    assign y[2] = i0[2] & ~s[0] & ~s[1] & ~s[2] |
                  i1[2] &  s[0] & ~s[1] & ~s[2] |
                  i2[2] & ~s[0] &  s[1] & ~s[2] |
                  i3[2] &  s[0] &  s[1] & ~s[2] |
                  i4[2] & ~s[0] & ~s[1] &  s[2] |
                  i5[2] &  s[0] & ~s[1] &  s[2] |
                  i6[2] & ~s[0] &  s[1] &  s[2] |
                  i7[2] &  s[0] &  s[1] &  s[2];

    // Bit 1 da saida
    assign y[1] = i0[1] & ~s[0] & ~s[1] & ~s[2] |
                  i1[1] &  s[0] & ~s[1] & ~s[2] |
                  i2[1] & ~s[0] &  s[1] & ~s[2] |
                  i3[1] &  s[0] &  s[1] & ~s[2] |
                  i4[1] & ~s[0] & ~s[1] &  s[2] |
                  i5[1] &  s[0] & ~s[1] &  s[2] |
                  i6[1] & ~s[0] &  s[1] &  s[2] |
                  i7[1] &  s[0] &  s[1] &  s[2];

    // Bit 0 da saida
    assign y[0] = i0[0] & ~s[0] & ~s[1] & ~s[2] |
                  i1[0] &  s[0] & ~s[1] & ~s[2] |
                  i2[0] & ~s[0] &  s[1] & ~s[2] |
                  i3[0] &  s[0] &  s[1] & ~s[2] |
                  i4[0] & ~s[0] & ~s[1] &  s[2] |
                  i5[0] &  s[0] & ~s[1] &  s[2] |
                  i6[0] & ~s[0] &  s[1] &  s[2] |
                  i7[0] &  s[0] &  s[1] &  s[2];

endmodule

`endif // MUX_8_1_LOGIC_V
