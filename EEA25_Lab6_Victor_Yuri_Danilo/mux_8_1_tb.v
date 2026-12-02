// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Laboratorio 06 - Parte 02
// Arquivo : mux_8_1_tb.v
// Descricao: Testbench do MUX 8:1 de 4 bits (mux_8_1_logic).
//            1) Cada canal recebe o proprio indice (i0=0, i1=1, ..., i7=7),
//               entao a saida deve ser igual a selecao S (teste de roteamento);
//            2) Repete com valores aleatorios nos 8 canais;
//            3) Compara com o valor esperado e conta os erros.
//
// Simulacao (Icarus Verilog):
//   iverilog -o mux_8_1_tb mux_8_1_tb.v
//   vvp mux_8_1_tb
//   gtkwave mux_8_1_tb.vcd      (formas de onda, opcional)
// =============================================================================

`include "mux_8_1_logic.v"

module mux_8_1_tb ();

    // Estimulos
    reg  [3:0] I0, I1, I2, I3, I4, I5, I6, I7;
    reg  [2:0] S;

    // Saida observada
    wire [3:0] Y;

    // Variaveis auxiliares
    reg  [3:0] esperado;
    integer    k, n;
    integer    erros;

    // Instancia do modulo sob teste
    mux_8_1_logic uut (
        .i0(I0), .i1(I1), .i2(I2), .i3(I3),
        .i4(I4), .i5(I5), .i6(I6), .i7(I7),
        .s (S),
        .y (Y)
    );

    // Modelo de referencia + comparacao com a saida do MUX
    task verifica;
        begin
            case (S)
                3'd0: esperado = I0;
                3'd1: esperado = I1;
                3'd2: esperado = I2;
                3'd3: esperado = I3;
                3'd4: esperado = I4;
                3'd5: esperado = I5;
                3'd6: esperado = I6;
                3'd7: esperado = I7;
            endcase
            if (Y !== esperado) begin
                erros = erros + 1;
                $display("  ERRO em t=%0t: S=%b -> Y=%b (esperado %b)",
                         $time, S, Y, esperado);
            end
        end
    endtask

    initial begin
        erros = 0;

        // ---------------------------------------------------------------
        // Teste 1: canal k recebe o valor k -> espera-se Y == S
        // ---------------------------------------------------------------
        I0 = 4'd0;  I1 = 4'd1;  I2 = 4'd2;  I3 = 4'd3;
        I4 = 4'd4;  I5 = 4'd5;  I6 = 4'd6;  I7 = 4'd7;
        for (k = 0; k < 8; k = k + 1) begin
            S = k;
            #10;
            verifica;
        end

        // ---------------------------------------------------------------
        // Teste 2: 4 conjuntos de entradas aleatorias x 8 selecoes
        // ---------------------------------------------------------------
        for (n = 0; n < 4; n = n + 1) begin
            I0 = $random;  I1 = $random;  I2 = $random;  I3 = $random;
            I4 = $random;  I5 = $random;  I6 = $random;  I7 = $random;
            for (k = 0; k < 8; k = k + 1) begin
                S = k;
                #10;
                verifica;
            end
        end

        // Resumo final
        if (erros == 0)
            $display("MUX 8:1 -> TODOS OS TESTES PASSARAM");
        else
            $display("MUX 8:1 -> %0d ERRO(S) ENCONTRADO(S)", erros);

        $finish;
    end

    // Acompanhamento no terminal (so selecao e saida, para nao poluir)
    initial begin
        $monitor("%4t: S=%b (%0d) | Y=%b (%0d)", $time, S, S, Y, Y);
    end

    // Arquivo de formas de onda
    initial begin
        $dumpfile("mux_8_1_tb.vcd");
        $dumpvars(0, mux_8_1_tb);
    end

endmodule
