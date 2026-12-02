// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Projeto Verilog (Exame)
// Arquivo  : alu.v
// Descricao: ULA de 32 bits do MIPS (Harris & Harris, Figura 5.17 / Exercicio
//            5.9), referenciada no Capitulo 7.
//
//   alucontrol | operacao
//   -----------+-------------------------------
//      000     | a AND b
//      001     | a OR  b
//      010     | a + b
//      110     | a - b
//      111     | SLT  (resultado = 1 se a < b, com sinal)
//
//   O bit alucontrol[2] inverte B e soma 1 (complemento de 2), de modo que o
//   mesmo somador realiza soma e subtracao. O SLT usa o bit de sinal de a-b.
//   A saida zero indica resultado nulo (usada pelo beq).
// =============================================================================

`ifndef ALU_V
`define ALU_V

module alu(input      [31:0] a, b,
           input      [2:0]  alucontrol,
           output reg [31:0] result,
           output            zero);

    wire [31:0] condinvb;   // B ou ~B, conforme alucontrol[2]
    wire [31:0] sum;        // a + B (ou a - b)

    assign condinvb = alucontrol[2] ? ~b : b;
    assign sum      = a + condinvb + alucontrol[2];

    always @(*)
        case (alucontrol[1:0])
            2'b00: result = a & condinvb;           // AND
            2'b01: result = a | condinvb;           // OR
            2'b10: result = sum;                    // ADD / SUB
            2'b11: result = {31'b0, sum[31]};       // SLT
        endcase

    assign zero = (result == 32'b0);

endmodule

`endif // ALU_V
