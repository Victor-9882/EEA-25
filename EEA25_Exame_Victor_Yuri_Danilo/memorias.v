// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Projeto Verilog (Exame)
// Arquivo  : memorias.v
// Descricao: Memorias externas ao processador (Harris & Harris, HDL Examples
//            7.14 e 7.15). Ambas com 64 palavras de 32 bits.
//
//   imem: memoria de instrucoes (somente leitura), carregada a partir do
//         arquivo memfile.dat (Figura 7.61). Leitura combinacional. Na FPGA
//         ela vira uma ROM em LUTs (o conteudo e fixo).
//
//   dmem: memoria de dados. Escrita na borda de subida de clk.
//         SYNC_READ = 0 -> leitura combinacional (livro, simulacao).
//         SYNC_READ = 1 -> leitura registrada em memclk (RAM de bloco da
//                          FPGA; ver explicacao em regfile.v).
// =============================================================================

`ifndef MEMORIAS_V
`define MEMORIAS_V

// -----------------------------------------------------------------------------
// Memoria de instrucoes (HDL Example 7.15)
// a = PC[7:2] (indice da palavra)
// -----------------------------------------------------------------------------
module imem(input  [5:0]  a,
            output [31:0] rd);

    reg [31:0] RAM [0:63];

    // memfile.dat contem o programa da Figura 7.61 completado com zeros ate
    // 64 palavras (0x00000000 = nop). Assim nenhuma posicao fica indefinida
    // na sintese (o yosys trataria posicoes indefinidas como "don't care").
    initial $readmemh("memfile.dat", RAM);

    assign rd = RAM[a];

endmodule

// -----------------------------------------------------------------------------
// Memoria de dados (HDL Example 7.14)
// Enderecamento por palavra: a[7:2] (enderecos 0..252)
// -----------------------------------------------------------------------------
module dmem #(parameter SYNC_READ = 0)
            (input         clk, memclk, we,
             input  [31:0] a, wd,
             output [31:0] rd);

    (* ram_style = "block" *) reg [31:0] RAM [63:0];

    integer i;
    initial
        for (i = 0; i < 64; i = i + 1)
            RAM[i] = 32'b0;

    // Escrita sincrona (clock do processador)
    always @(posedge clk)
        if (we) RAM[a[7:2]] <= wd;

    generate
        if (SYNC_READ == 0) begin : g_async
            // Leitura combinacional (livro)
            assign rd = RAM[a[7:2]];
        end else begin : g_sync
            // Leitura registrada no clock rapido (FPGA)
            reg [31:0] q;
            always @(posedge memclk)
                q <= RAM[a[7:2]];
            assign rd = q;
        end
    endgenerate

endmodule

`endif // MEMORIAS_V
