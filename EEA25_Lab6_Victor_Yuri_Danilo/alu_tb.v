// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Laboratorio 06 - Parte 03
// Arquivo : alu_tb.v
// Descricao: Testbench da ALU, transcrito da Figura 4 do roteiro.
//            Aplica uma operacao diferente a cada 1 unidade de tempo e
//            imprime A, B, OP, RESULT e a zero flag a cada mudanca.
//
// Simulacao (Icarus Verilog):
//   iverilog -o alu_tb alu_tb.v
//   vvp alu_tb
//   gtkwave alu_tb.vcd          (formas de onda, opcional)
//
// Resultados esperados:
//   t | A | B | OP  | operacao | RESULT | Z_FLAG
//   0 | 1 | 2 | 000 | AND      | 0000   | 1
//   1 | 2 | 3 | 001 | OR       | 0011   | 0
//   2 | 1 | 3 | 010 | ADD      | 0100   | 0
//   3 | 2 | 1 | 011 | SHL      | 0100   | 0
//   4 | 2 | 1 | 100 | SUB      | 0001   | 0
//   5 | 4 | 1 | 101 | SHR      | 0010   | 0
//   6 | 6 | 2 | 110 | A < B    | 0000   | 1
//   7 | 3 | 2 | 111 | XOR      | 0001   | 0
// =============================================================================

`include "alu.v"

module alu_tb ();

    // Parametros: largura dos dados e do codigo de operacao
    parameter DATA_WIDTH    = 4;
    parameter OPCODE_LENGTH = 3;

    // Estimulos aplicados a ALU
    reg [DATA_WIDTH - 1:0]    A;
    reg [DATA_WIDTH - 1:0]    B;
    reg [OPCODE_LENGTH - 1:0] OP;

    // Saidas observadas
    wire [DATA_WIDTH - 1:0] RESULT;
    wire F_ZERO;

    // Instancia da ALU (UUT) com ligacao por nome
    alu uut(    .src_a(A),
                .src_b(B),
                .operation(OP),
                .alu_result(RESULT),
                .zero_flag(F_ZERO)
           );

    // Sequencia de estimulos: uma operacao por unidade de tempo (#1).
    // Obs.: as constantes 4'bxxxx do roteiro tem 4 bits, mas OP tem 3;
    // o simulador descarta o bit mais significativo (que e 0), entao o
    // comportamento e o esperado (pode aparecer um aviso de truncamento).
    initial
        begin
               A = 1;   B = 2;   OP = 4'b0000;   // AND
            #1 A = 2;   B = 3;   OP = 4'b0001;   // OR
            #1 A = 1;   B = 3;   OP = 4'b0010;   // soma
            #1 A = 2;   B = 1;   OP = 4'b0011;   // shift a esquerda
            #1 A = 2;   B = 1;   OP = 4'b0100;   // subtracao
            #1 A = 4;   B = 1;   OP = 4'b0101;   // shift a direita
            #1 A = 6;   B = 2;   OP = 4'b0110;   // A < B
            #1 A = 3;   B = 2;   OP = 4'b0111;   // XOR
        end

    // $monitor imprime a linha sempre que um dos sinais muda;
    // a simulacao termina em t = 20
    initial begin
        $monitor($time," A = %d, B = %d, OP = %b, RESULT = %b, Z_FLAG = %b",
                 A, B, OP, RESULT, F_ZERO);
        #20 $finish;
    end

    // Geracao do arquivo VCD para visualizacao das formas de onda
    initial
        begin
            $dumpfile("alu_tb.vcd");
            $dumpvars(0, alu_tb);
        end

endmodule
