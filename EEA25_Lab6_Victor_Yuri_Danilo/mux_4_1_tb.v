// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Laboratorio 06 - Parte 01
// Arquivo : mux_4_1_tb.v
// Descricao: Testbench do MUX 4:1 de 4 bits (mux_4_1_logic).
//            1) Usa valores distintos em cada canal e percorre as 4
//               combinacoes de selecao (teste de roteamento);
//            2) Repete com valores aleatorios (teste de cada bit);
//            3) Compara a saida com o valor esperado e conta os erros.
//
// Simulacao (Icarus Verilog):
//   iverilog -o mux_4_1_tb mux_4_1_tb.v
//   vvp mux_4_1_tb
//   gtkwave mux_4_1_tb.vcd      (formas de onda, opcional)
// =============================================================================

`include "mux_4_1_logic.v"

module mux_4_1_tb ();

    // Estimulos (reg, pois recebem valores dentro de blocos initial)
    reg  [3:0] I0, I1, I2, I3;
    reg  [1:0] S;

    // Saida observada (wire, pois e dirigida pelo modulo testado)
    wire [3:0] Y;

    // Variaveis auxiliares do testbench
    reg  [3:0] esperado;   // valor que a saida deveria ter
    integer    k, n;       // contadores de laco
    integer    erros;      // numero de falhas detectadas

    // Instancia do modulo sob teste (UUT - Unit Under Test),
    // com ligacao das portas por nome
    mux_4_1_logic uut (
        .i0(I0),
        .i1(I1),
        .i2(I2),
        .i3(I3),
        .s (S),
        .y (Y)
    );

    // Tarefa de verificacao: calcula o valor esperado a partir de S
    // (modelo comportamental de referencia) e compara com a saida Y.
    task verifica;
        begin
            case (S)
                2'b00: esperado = I0;
                2'b01: esperado = I1;
                2'b10: esperado = I2;
                2'b11: esperado = I3;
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
        // Teste 1: valores fixos e distintos em cada canal, para ficar
        // facil enxergar qual canal foi selecionado
        // ---------------------------------------------------------------
        I0 = 4'hA;  I1 = 4'h5;  I2 = 4'hC;  I3 = 4'h3;
        for (k = 0; k < 4; k = k + 1) begin
            S = k;          // aplica a selecao
            #10;            // aguarda a logica combinacional estabilizar
            verifica;
        end

        // ---------------------------------------------------------------
        // Teste 2: 5 conjuntos de entradas aleatorias x 4 selecoes
        // ---------------------------------------------------------------
        for (n = 0; n < 5; n = n + 1) begin
            I0 = $random;  I1 = $random;  I2 = $random;  I3 = $random;
            for (k = 0; k < 4; k = k + 1) begin
                S = k;
                #10;
                verifica;
            end
        end

        // Resumo final
        if (erros == 0)
            $display("MUX 4:1 -> TODOS OS TESTES PASSARAM");
        else
            $display("MUX 4:1 -> %0d ERRO(S) ENCONTRADO(S)", erros);

        $finish;
    end

    // Imprime no terminal sempre que algum sinal monitorado muda
    initial begin
        $monitor("%4t: I0=%b I1=%b I2=%b I3=%b | S=%b | Y=%b",
                 $time, I0, I1, I2, I3, S, Y);
    end

    // Gera o arquivo de formas de onda para visualizacao no GTKWave
    initial begin
        $dumpfile("mux_4_1_tb.vcd");
        $dumpvars(0, mux_4_1_tb);
    end

endmodule
