// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Projeto Verilog (Exame)
// Arquivo  : testbench.v
// Descricao: Testbench do MIPS ciclo unico (Harris & Harris, secao 7.6.3,
//            HDL Example 7.12), adaptado de SystemVerilog para Verilog.
//
// O programa de teste (Figura 7.60, arquivo memfile.dat) usa todas as
// instrucoes suportadas (add, sub, and, or, slt, lw, sw, beq tomado e nao
// tomado, addi e j). Se tudo funcionar, ele escreve o valor 7 no endereco 84.
// =============================================================================

`timescale 1ns/1ps

`include "top.v"

module testbench();

    reg         clk;
    reg         reset;

    wire [31:0] writedata, dataadr;
    wire        memwrite;

    integer erros = 0;

    // -------------------------------------------------- dispositivo em teste
    top dut(.clk(clk), .reset(reset),
            .writedata(writedata), .dataadr(dataadr), .memwrite(memwrite));

    // ------------------------------------- sinais extras para o GTKWave
    // O Icarus nao grava arrays (banco de registradores, memoria) no VCD.
    // Estes fios copiam as posicoes usadas pelo programa de teste para que
    // aparecam na forma de onda (tela pronta em mips.gtkw). RAM[20] e o
    // endereco 80 e RAM[21] o endereco 84. mnem e o nome da instrucao atual,
    // para ver em ASCII no GTKWave.
    wire [31:0]    r2    = dut.mips.dp.rf.g_async.u_rf.rf[2];
    wire [31:0]    r3    = dut.mips.dp.rf.g_async.u_rf.rf[3];
    wire [31:0]    r4    = dut.mips.dp.rf.g_async.u_rf.rf[4];
    wire [31:0]    r5    = dut.mips.dp.rf.g_async.u_rf.rf[5];
    wire [31:0]    r7    = dut.mips.dp.rf.g_async.u_rf.rf[7];
    wire [31:0]    mem80 = dut.dmem.RAM[20];
    wire [31:0]    mem84 = dut.dmem.RAM[21];
    wire [8*4-1:0] mnem  = mnemonico(dut.instr);

    // --------------------------------------------------- inicializa o teste
    initial begin
        $dumpfile("mips.vcd");
        $dumpvars(0, testbench);
        reset <= 1; #22; reset <= 0;
    end

    // ------------------------------------ gera o clock (periodo de 10 ns)
    always begin
        clk <= 1; #5; clk <= 0; #5;
    end

    // -------------------------------------------------------- timeout
    initial begin
        #2000;
        $display("Simulation failed: timeout (mem[84] nunca foi escrita)");
        $finish;
    end

    // ===================================================================
    // Trace e verificacoes extras
    // ===================================================================

    // Sequencia de PCs esperada para o programa da Figura 7.60.
    // 0x24 (addi apos beq tomado) e 0x40 (addi apos j) NAO devem executar.
    reg [31:0] pc_esperado [0:15];
    integer    n_instr = 0;

    initial begin
        pc_esperado[0]  = 32'h00; pc_esperado[1]  = 32'h04;
        pc_esperado[2]  = 32'h08; pc_esperado[3]  = 32'h0c;
        pc_esperado[4]  = 32'h10; pc_esperado[5]  = 32'h14;
        pc_esperado[6]  = 32'h18; pc_esperado[7]  = 32'h1c; // beq nao tomado
        pc_esperado[8]  = 32'h20; pc_esperado[9]  = 32'h28; // beq tomado
        pc_esperado[10] = 32'h2c; pc_esperado[11] = 32'h30;
        pc_esperado[12] = 32'h34; pc_esperado[13] = 32'h38;
        pc_esperado[14] = 32'h3c; pc_esperado[15] = 32'h44; // j tomado
    end

    // Nome da instrucao (apenas para o trace)
    function [8*4-1:0] mnemonico(input [31:0] ins);
        case (ins[31:26])
            6'b000000: case (ins[5:0])
                           6'b100000: mnemonico = "add ";
                           6'b100010: mnemonico = "sub ";
                           6'b100100: mnemonico = "and ";
                           6'b100101: mnemonico = "or  ";
                           6'b101010: mnemonico = "slt ";
                           default:   mnemonico = "R?? ";
                       endcase
            6'b100011: mnemonico = "lw  ";
            6'b101011: mnemonico = "sw  ";
            6'b000100: mnemonico = "beq ";
            6'b001000: mnemonico = "addi";
            6'b000010: mnemonico = "j   ";
            default:   mnemonico = "??? ";
        endcase
    endfunction

    // Um registro por instrucao executada (amostrado antes da borda de subida)
    always @(negedge clk) begin
        if (!reset) begin
            $write("[%4d ns] PC=%h  %h  %s", $time, dut.pc, dut.instr,
                   mnemonico(dut.instr));
            if (dut.mips.regwrite)
                $write("  $%0d <= %0d", dut.mips.dp.writereg,
                       $signed(dut.mips.dp.result));
            if (memwrite)
                $write("  mem[%0d] <= %0d", dataadr, writedata);
            if (dut.mips.pcsrc) $write("  (desvio tomado)");
            if (dut.mips.jump)  $write("  (salto)");
            $write("\n");

            if (n_instr < 16 && dut.pc !== pc_esperado[n_instr]) begin
                $display("  ERRO: PC esperado %h", pc_esperado[n_instr]);
                erros = erros + 1;
            end
            n_instr = n_instr + 1;
        end
    end

    // -------------------------------------------- verificacao (como no livro)
    // (feita depois do trace, no mesmo bloco, para o trace da ultima
    //  instrucao aparecer antes do resultado)
    always @(negedge clk) begin
        #1;
        if (memwrite) begin
            if (dataadr === 84 & writedata === 7) begin
                verifica_final;
                if (erros == 0) $display("Simulation succeeded");
                else            $display("Simulation failed (%0d erros)", erros);
                $finish;
            end else if (dataadr !== 80) begin
                $display("Simulation failed: escrita inesperada mem[%0d] = %0d",
                         dataadr, writedata);
                $finish;
            end
        end
    end

    // Confere o estado final dos registradores e da memoria
    task confere(input [8*7-1:0] nome, input [31:0] valor, input [31:0] esperado);
        begin
            if (valor !== esperado) begin
                $display("  ERRO: %s = %0d (esperado %0d)", nome, valor, esperado);
                erros = erros + 1;
            end else
                $display("  ok  : %s = %0d", nome, valor);
        end
    endtask

    task verifica_final;
        begin
            $display("Verificacao do estado final:");
            confere("$2",     dut.mips.dp.rf.g_async.u_rf.rf[2], 32'd7);
            confere("$3",     dut.mips.dp.rf.g_async.u_rf.rf[3], 32'd12);
            confere("$4",     dut.mips.dp.rf.g_async.u_rf.rf[4], 32'd1);
            confere("$5",     dut.mips.dp.rf.g_async.u_rf.rf[5], 32'd11);
            confere("$7",     dut.mips.dp.rf.g_async.u_rf.rf[7], 32'd7);
            confere("mem[80]", dut.dmem.RAM[20],                 32'd7);
            confere("n_inst", n_instr,                           32'd16);
        end
    endtask

endmodule
