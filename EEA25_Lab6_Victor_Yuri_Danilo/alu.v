// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Laboratorio 06 - Parte 03
// Arquivo : alu.v
// Descricao: ALU simplificada de 4 bits (Figura 2), com a estrutura da
//            Figura 3. As 8 operacoes sao calculadas em paralelo (w0..w7)
//            e o MUX 8:1 da Parte 02 escolhe qual delas vai para a saida.
//
// Codigos de operacao (operation = {s2, s1, s0}):
//      000 -> w0 = A AND B
//      001 -> w1 = A OR  B
//      010 -> w2 = A + B          (soma, 4 bits: vai-um descartado)
//      011 -> w3 = A << B         (deslocamento logico a esquerda)
//      100 -> w4 = A - B          (subtracao em complemento de 2)
//      101 -> w5 = A >> B         (deslocamento logico a direita)
//      110 -> w6 = (A < B) ? 1:0  (AltB, "set on less than", sem sinal)
//      111 -> w7 = A XOR B
//
// zero_flag = 1 quando o resultado da ALU e 0000.
// =============================================================================

`ifndef ALU_V
`define ALU_V

`include "mux_8_1_logic.v"

module alu (
    src_a,
    src_b,
    operation,
    alu_result,
    zero_flag
);

    // -------------------------------------------------------------------------
    // Declaracao das portas (estilo Verilog-1995, como na Figura 3:
    // nomes na lista do modulo e direcao/largura declaradas aqui)
    // -------------------------------------------------------------------------
    input  [3:0] src_a;        // operando A
    input  [3:0] src_b;        // operando B
    input  [2:0] operation;    // selecao da operacao (S2 S1 S0)
    output [3:0] alu_result;   // resultado selecionado pelo MUX
    output       zero_flag;    // flag de resultado zero

    // -------------------------------------------------------------------------
    // Fios internos: saida de cada bloco funcional da Figura 2
    // -------------------------------------------------------------------------
    wire [3:0] w0, w1, w2, w3, w4, w5, w6, w7;

    // Blocos funcionais - todos operam ao mesmo tempo sobre A e B
    assign w0 = src_a & src_b;                         // AND bit a bit
    assign w1 = src_a | src_b;                         // OR  bit a bit
    assign w2 = src_a + src_b;                         // soma
    assign w3 = src_a << src_b;                        // shift esquerda B posicoes
    assign w4 = src_a - src_b;                         // subtracao
    assign w5 = src_a >> src_b;                        // shift direita B posicoes
    assign w6 = (src_a < src_b) ? 4'b0001 : 4'b0000;   // A menor que B?
    assign w7 = src_a ^ src_b;                         // XOR bit a bit

    // -------------------------------------------------------------------------
    // MUX 8:1 (Parte 02): a entrada de canal k recebe o bloco wk,
    // de modo que operation = k entrega o resultado da operacao k
    // -------------------------------------------------------------------------
    mux_8_1_logic mux (
        .i0(w0), .i1(w1), .i2(w2), .i3(w3),
        .i4(w4), .i5(w5), .i6(w6), .i7(w7),
        .s (operation),
        .y (alu_result)
    );

    // -------------------------------------------------------------------------
    // Flag de zero: NOR de todos os bits do resultado.
    // O operador de reducao |alu_result faz OR entre os 4 bits;
    // negado (~) vale 1 apenas quando todos os bits sao 0.
    // -------------------------------------------------------------------------
    assign zero_flag = ~|alu_result;

endmodule

`endif // ALU_V
