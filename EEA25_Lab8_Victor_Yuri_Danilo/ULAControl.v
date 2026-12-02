// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Laboratorio 08
// Arquivo  : ULAControl.v
// Descricao: Unidade de Controle da ULA (Tabela 1). A partir do OpALU (vindo
//            da unidade de controle principal) e do campo funct da instrucao,
//            gera o codigo de 4 bits que seleciona a operacao da ULA.
//
//   Instrucao   | OpALU | funct  | Acao da ULA      | inputALU
//   ------------+-------+--------+------------------+---------
//   LW / SW     |  00   | XXXXXX | add              |  0010
//   BEQ         |  01   | XXXXXX | subtract         |  0110
//   tipo R      |  10   | 100000 | add              |  0010
//   tipo R      |  10   | 100010 | subtract         |  0110
//   tipo R      |  10   | 100100 | AND              |  0000
//   tipo R      |  10   | 100101 | OR               |  0001
//   tipo R      |  10   | 101010 | set on less than |  0111
//
// Obs.: a logica e combinacional (always @*). A entrada clk e mantida apenas
//       para respeitar a interface fornecida no modelo; assim o codigo de
//       controle ja esta estavel quando a ULA registra o resultado na borda
//       de subida do clock.
// =============================================================================

`ifndef ULACONTROL_V
`define ULACONTROL_V

module ULAControl(input            clk,
                  input      [0:1] OpALU,
                  input      [0:5] funct,
                  output reg [0:3] inputALU);

    always @(*) begin
        case (OpALU)
            2'b00: inputALU = 4'b0010;              // LW / SW -> add
            2'b01: inputALU = 4'b0110;              // BEQ     -> subtract
            2'b10: begin                            // tipo R  -> depende de funct
                case (funct)
                    6'b100000: inputALU = 4'b0010;  // add
                    6'b100010: inputALU = 4'b0110;  // sub
                    6'b100100: inputALU = 4'b0000;  // and
                    6'b100101: inputALU = 4'b0001;  // or
                    6'b101010: inputALU = 4'b0111;  // slt
                    default:   inputALU = 4'bxxxx;  // funct nao suportado
                endcase
            end
            default: inputALU = 4'bxxxx;            // OpALU nao suportado
        endcase
    end

endmodule

`endif // ULACONTROL_V
