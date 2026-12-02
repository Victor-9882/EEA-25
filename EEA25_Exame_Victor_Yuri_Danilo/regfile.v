// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Projeto Verilog (Exame)
// Arquivo  : regfile.v
// Descricao: Banco de registradores 32 x 32 bits com 2 portas de leitura e
//            1 porta de escrita (Harris & Harris, HDL Example 7.6).
//            O registrador $0 sempre e lido como zero.
//
// Parametro SYNC_READ:
//   0 -> versao do livro: leitura combinacional (assincrona), escrita na
//        borda de subida de clk. Usada na simulacao com o testbench 7.6.3.
//   1 -> versao para FPGA: o iCE40LP1K (IceSugar Nano) tem apenas 1280
//        celulas logicas, insuficientes para 32x32 flip-flops + muxes de
//        leitura. Por isso o banco e mapeado na RAM em bloco (EBR), que so
//        permite leitura registrada. A leitura e feita na borda de memclk,
//        um clock bem mais rapido que o clock do processador, de modo que,
//        do ponto de vista do processador, o comportamento e o mesmo da
//        leitura combinacional (o dado fica pronto poucos ciclos de memclk
//        depois que o endereco muda, muito antes da proxima borda de clk).
//        Como a EBR tem uma unica porta de leitura, o banco e duplicado
//        (uma copia para rd1 e outra para rd2), ambas escritas juntas.
// =============================================================================

`ifndef REGFILE_V
`define REGFILE_V

module regfile #(parameter SYNC_READ = 0)
               (input         clk,      // clock do processador (escrita)
                input         memclk,   // clock de leitura (so SYNC_READ=1)
                input         we3,      // habilita escrita
                input  [4:0]  ra1, ra2, // enderecos de leitura (rs, rt)
                input  [4:0]  wa3,      // endereco de escrita
                input  [31:0] wd3,      // dado a escrever
                output [31:0] rd1, rd2);

    generate
        if (SYNC_READ == 0) begin : g_async
            regfile_async u_rf (.clk(clk), .we3(we3),
                                .ra1(ra1), .ra2(ra2), .wa3(wa3), .wd3(wd3),
                                .rd1(rd1), .rd2(rd2));
        end else begin : g_sync
            regfile_sync u_rf (.clk(clk), .memclk(memclk), .we3(we3),
                               .ra1(ra1), .ra2(ra2), .wa3(wa3), .wd3(wd3),
                               .rd1(rd1), .rd2(rd2));
        end
    endgenerate

endmodule

// -----------------------------------------------------------------------------
// Versao do livro: leitura combinacional
// -----------------------------------------------------------------------------
module regfile_async(input         clk,
                     input         we3,
                     input  [4:0]  ra1, ra2, wa3,
                     input  [31:0] wd3,
                     output [31:0] rd1, rd2);

    reg [31:0] rf [31:0];

    // Escrita na borda de subida do clock
    always @(posedge clk)
        if (we3) rf[wa3] <= wd3;

    // Leitura combinacional; $0 vale sempre 0
    assign rd1 = (ra1 != 5'd0) ? rf[ra1] : 32'b0;
    assign rd2 = (ra2 != 5'd0) ? rf[ra2] : 32'b0;

endmodule

// -----------------------------------------------------------------------------
// Versao FPGA: duas copias em RAM de bloco, leitura registrada em memclk
// -----------------------------------------------------------------------------
module regfile_sync(input         clk, memclk,
                    input         we3,
                    input  [4:0]  ra1, ra2, wa3,
                    input  [31:0] wd3,
                    output [31:0] rd1, rd2);

    (* ram_style = "block" *) reg [31:0] rf_a [31:0];  // copia lida por rd1
    (* ram_style = "block" *) reg [31:0] rf_b [31:0];  // copia lida por rd2

    reg [31:0] q1, q2;          // saidas registradas das RAMs
    reg [4:0]  ra1_q, ra2_q;    // enderecos registrados (teste de $0)

    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            rf_a[i] = 32'b0;
            rf_b[i] = 32'b0;
        end
    end

    // Escrita (clock do processador): as duas copias recebem o mesmo dado
    always @(posedge clk)
        if (we3) begin
            rf_a[wa3] <= wd3;
            rf_b[wa3] <= wd3;
        end

    // Leitura registrada (clock rapido)
    always @(posedge memclk) begin
        q1    <= rf_a[ra1];
        q2    <= rf_b[ra2];
        ra1_q <= ra1;
        ra2_q <= ra2;
    end

    assign rd1 = (ra1_q != 5'd0) ? q1 : 32'b0;
    assign rd2 = (ra2_q != 5'd0) ? q2 : 32'b0;

endmodule

`endif // REGFILE_V
