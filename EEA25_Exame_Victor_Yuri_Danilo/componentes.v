// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Projeto Verilog (Exame)
// Arquivo  : componentes.v
// Descricao: Blocos genericos do datapath (Harris & Harris, secao 7.6.2):
//            somador, deslocamento de 2 bits, extensao de sinal,
//            flip-flop com reset assincrono e multiplexador 2:1.
//            Traducao para Verilog dos HDL Examples 7.7 a 7.11.
// =============================================================================

`ifndef COMPONENTES_V
`define COMPONENTES_V

// -----------------------------------------------------------------------------
// Somador de 32 bits (HDL Example 7.7)
// -----------------------------------------------------------------------------
module adder(input  [31:0] a, b,
             output [31:0] y);

    assign y = a + b;

endmodule

// -----------------------------------------------------------------------------
// Deslocamento a esquerda de 2 bits = multiplicacao por 4 (HDL Example 7.8)
// Usado para transformar o offset de palavra do beq em offset de byte.
// -----------------------------------------------------------------------------
module sl2(input  [31:0] a,
           output [31:0] y);

    assign y = {a[29:0], 2'b00};

endmodule

// -----------------------------------------------------------------------------
// Extensao de sinal 16 -> 32 bits (HDL Example 7.9)
// -----------------------------------------------------------------------------
module signext(input  [15:0] a,
               output [31:0] y);

    assign y = {{16{a[15]}}, a};

endmodule

// -----------------------------------------------------------------------------
// Flip-flop (registrador) com reset assincrono (HDL Example 7.10)
// Usado como registrador do PC.
// -----------------------------------------------------------------------------
module flopr #(parameter WIDTH = 8)
              (input                  clk, reset,
               input      [WIDTH-1:0] d,
               output reg [WIDTH-1:0] q);

    always @(posedge clk, posedge reset)
        if (reset) q <= {WIDTH{1'b0}};
        else       q <= d;

endmodule

// -----------------------------------------------------------------------------
// Multiplexador 2:1 (HDL Example 7.11)
// -----------------------------------------------------------------------------
module mux2 #(parameter WIDTH = 8)
             (input  [WIDTH-1:0] d0, d1,
              input              s,
              output [WIDTH-1:0] y);

    assign y = s ? d1 : d0;

endmodule

`endif // COMPONENTES_V
