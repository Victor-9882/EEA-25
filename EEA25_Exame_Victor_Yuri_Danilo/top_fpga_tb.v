// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Projeto Verilog (Exame)
// Arquivo  : top_fpga_tb.v
// Descricao: Testbench da versao para FPGA (top_fpga.v). Simula exatamente o
//            que vai para a placa (memorias com leitura registrada, divisor
//            de clock, power-on reset), com DIV_BITS reduzido para a
//            simulacao ser rapida. Aplica as mesmas verificacoes do
//            testbench do livro e confere o LED de sucesso.
// =============================================================================

`timescale 1ns/1ps

`include "top_fpga.v"

module top_fpga_tb();

    reg        clk = 1'b0;
    wire       led;
    wire [7:0] dbg;

    integer erros = 0;

    // cpu_clk = clk / 2^3: 8 ciclos de memclk por instrucao
    top_fpga #(.DIV_BITS(3)) dut(.clk(clk), .rst_n(1'b1), .led(led), .dbg(dbg));

    always #41.667 clk = ~clk;      // 12 MHz

    initial begin
        $dumpfile("top_fpga.vcd");
        $dumpvars(0, top_fpga_tb);
    end

    // Mesma verificacao do testbench do livro, no clock do processador
    always @(negedge dut.cpu_clk) begin
        if (!dut.reset && dut.memwrite) begin
            $display("[%0d ns] PC=%h sw mem[%0d] <= %0d", $time, dut.pc,
                     dut.dataadr, dut.writedata);
            if (dut.dataadr === 84 && dut.writedata === 7) begin
                @(posedge dut.cpu_clk); #1;
                confere("$2", dut.mips.dp.rf.g_sync.u_rf.rf_a[2], 7);
                confere("$3", dut.mips.dp.rf.g_sync.u_rf.rf_a[3], 12);
                confere("$4", dut.mips.dp.rf.g_sync.u_rf.rf_a[4], 1);
                confere("$5", dut.mips.dp.rf.g_sync.u_rf.rf_a[5], 11);
                confere("$7", dut.mips.dp.rf.g_sync.u_rf.rf_a[7], 7);
                confere("led", led, 1);
                confere("dbg7", dbg[7], 1);
                if (erros == 0) $display("FPGA simulation succeeded");
                else            $display("FPGA simulation failed (%0d erros)", erros);
                $finish;
            end else if (dut.dataadr !== 80) begin
                $display("FPGA simulation failed");
                $finish;
            end
        end
    end

    initial begin
        #100000;
        $display("FPGA simulation failed: timeout");
        $finish;
    end

    task confere(input [8*4-1:0] nome, input [31:0] valor, input [31:0] esperado);
        if (valor !== esperado) begin
            $display("  ERRO: %s = %0d (esperado %0d)", nome, valor, esperado);
            erros = erros + 1;
        end else
            $display("  ok  : %s = %0d", nome, valor);
    endtask

endmodule
