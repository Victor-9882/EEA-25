// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Projeto Verilog (Exame)
// Arquivo  : top_fpga.v
// Descricao: Topo para a FPGA IceSugar Nano (iCE40LP1K-CM36, clock 12 MHz).
//
// Estrutura:
//   - clk (12 MHz) e usado como clock rapido das memorias em bloco (memclk);
//   - um divisor gera cpu_clk = 12 MHz / 2^DIV_BITS, o clock do processador.
//     Com DIV_BITS = 22, cpu_clk ~ 2,9 Hz: da para ver cada instrucao;
//   - reset: power-on reset automatico + botao opcional rst_n (ativo em 0,
//     com pull-up interno, pode ficar desconectado);
//   - o mesmo processador (mips.v) e a mesma memoria de instrucoes
//     (memfile.dat) da simulacao, mas com banco de registradores e memoria
//     de dados mapeados em RAM de bloco (SYNC_MEM = 1; ver regfile.v).
//
// Saidas:
//   led      : pisca no ritmo de cpu_clk enquanto o programa roda;
//              ACESO FIXO  -> sucesso (sw escreveu 7 no endereco 84);
//              APAGADO FIXO -> falha (escrita em endereco diferente de 80/84).
//   dbg[5:0] : PC[7:2] (indice da instrucao em execucao), no PMOD;
//   dbg[6]   : memwrite (acende nos dois sw);
//   dbg[7]   : sucesso.
//
// Observacao: depois do ultimo sw (0x44) o PC segue por posicoes zeradas da
// memoria (instrucao 0x00000000 = nop) e, ao estourar PC[7:2], o programa
// recomeca do endereco 0. O indicador de sucesso permanece aceso.
// =============================================================================

`ifndef TOP_FPGA_V
`define TOP_FPGA_V

`include "mips.v"
`include "memorias.v"

module top_fpga #(parameter DIV_BITS = 22)
                (input        clk,      // 12 MHz (pino D1)
                 input        rst_n,    // reset opcional, ativo em 0
                 output       led,      // LED da placa (pino B6)
                 output [7:0] dbg);     // PMOD de depuracao

    // ------------------------------------------------ power-on reset (12 MHz)
    reg [3:0] por_cnt = 4'd0;
    wire      por_done = &por_cnt;

    always @(posedge clk)
        if (!por_done) por_cnt <= por_cnt + 4'd1;

    // Sincroniza o botao de reset com o clock de 12 MHz
    reg [1:0] rst_n_sync = 2'b00;
    always @(posedge clk)
        rst_n_sync <= {rst_n_sync[0], rst_n};

    wire raw_reset = ~por_done | ~rst_n_sync[1];

    // ------------------------------------------- divisor de clock (cpu_clk)
    reg [DIV_BITS-1:0] div = {DIV_BITS{1'b0}};
    always @(posedge clk)
        div <= div + 1'b1;

    wire cpu_clk = div[DIV_BITS-1];

    // Reset do processador: ativado de forma assincrona e liberado de forma
    // sincrona com cpu_clk
    reg [1:0] rst_cpu = 2'b11;
    always @(posedge cpu_clk, posedge raw_reset)
        if (raw_reset) rst_cpu <= 2'b11;
        else           rst_cpu <= {rst_cpu[0], 1'b0};

    wire reset = rst_cpu[1];

    // ------------------------------------------------ processador + memorias
    wire [31:0] pc, instr, readdata, writedata, dataadr;
    wire        memwrite;

    mips #(.SYNC_MEM(1)) mips
               (.clk(cpu_clk), .memclk(clk), .reset(reset),
                .pc(pc), .instr(instr), .memwrite(memwrite),
                .aluout(dataadr), .writedata(writedata),
                .readdata(readdata));

    imem imem  (.a(pc[7:2]), .rd(instr));

    dmem #(.SYNC_READ(1)) dmem
               (.clk(cpu_clk), .memclk(clk), .we(memwrite),
                .a(dataadr), .wd(writedata), .rd(readdata));

    // ------------------------------- verificacao em hardware (como no testbench)
    reg success = 1'b0;
    reg fail    = 1'b0;

    always @(posedge cpu_clk)
        if (reset) begin
            success <= 1'b0;
            fail    <= 1'b0;
        end else if (memwrite) begin
            if (dataadr == 32'd84 && writedata == 32'd7)
                success <= 1'b1;
            else if (dataadr != 32'd80)
                fail <= 1'b1;
        end

    // ---------------------------------------------------------------- saidas
    assign led = success ? 1'b1 : (fail ? 1'b0 : cpu_clk);
    assign dbg = {success, memwrite, pc[7:2]};

endmodule

`endif // TOP_FPGA_V
