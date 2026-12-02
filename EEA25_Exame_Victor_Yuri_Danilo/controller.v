// =============================================================================
// EEA-25 - Sistemas Digitais Programaveis | Projeto Verilog (Exame)
// Arquivo  : controller.v
// Descricao: Unidade de controle do MIPS ciclo unico (Harris & Harris,
//            HDL Examples 7.2, 7.3 e 7.4): decodificador principal (maindec),
//            decodificador da ULA (aludec) e logica de desvio (PCSrc).
//
// Instrucoes suportadas: add, sub, and, or, slt (tipo R), lw, sw, beq,
//                        addi e j.
// =============================================================================

`ifndef CONTROLLER_V
`define CONTROLLER_V

// -----------------------------------------------------------------------------
// Controlador (HDL Example 7.2)
// -----------------------------------------------------------------------------
module controller(input  [5:0] op, funct,
                  input        zero,
                  output       memtoreg, memwrite,
                  output       pcsrc, alusrc,
                  output       regdst, regwrite,
                  output       jump,
                  output [2:0] alucontrol);

    wire [1:0] aluop;
    wire       branch;

    maindec md(.op(op), .memtoreg(memtoreg), .memwrite(memwrite),
               .branch(branch), .alusrc(alusrc), .regdst(regdst),
               .regwrite(regwrite), .jump(jump), .aluop(aluop));

    aludec  ad(.funct(funct), .aluop(aluop), .alucontrol(alucontrol));

    // Desvio do beq: tomado quando branch=1 e a subtracao rs-rt deu zero
    assign pcsrc = branch & zero;

endmodule

// -----------------------------------------------------------------------------
// Decodificador principal (HDL Example 7.3 / Tabela 7.5)
//
//   Instrucao | op     | RegWrite RegDst ALUSrc Branch MemWrite MemtoReg Jump ALUOp
//   ----------+--------+---------------------------------------------------------
//   tipo R    | 000000 |    1       1      0      0       0        0      0    10
//   lw        | 100011 |    1       0      1      0       0        1      0    00
//   sw        | 101011 |    0       X      1      0       1        X      0    00
//   beq       | 000100 |    0       X      0      1       0        X      0    01
//   addi      | 001000 |    1       0      1      0       0        0      0    00
//   j         | 000010 |    0       X      X      X       0        X      1    XX
//   (os X foram fixados em 0, como no livro)
// -----------------------------------------------------------------------------
module maindec(input  [5:0] op,
               output       memtoreg, memwrite,
               output       branch, alusrc,
               output       regdst, regwrite,
               output       jump,
               output [1:0] aluop);

    reg [8:0] controls;

    assign {regwrite, regdst, alusrc, branch, memwrite,
            memtoreg, jump, aluop} = controls;

    always @(*)
        case (op)
            6'b000000: controls = 9'b110000010; // tipo R
            6'b100011: controls = 9'b101001000; // lw
            6'b101011: controls = 9'b001010000; // sw
            6'b000100: controls = 9'b000100001; // beq
            6'b001000: controls = 9'b101000000; // addi
            6'b000010: controls = 9'b000000100; // j
            // Opcode nao suportado: o livro usa 9'bx (don't care). Aqui usamos
            // zeros para que uma instrucao ilegal nao altere o estado
            // (nao escreve em registrador nem na memoria).
            default:   controls = 9'b000000000;
        endcase

endmodule

// -----------------------------------------------------------------------------
// Decodificador da ULA (HDL Example 7.4 / Tabela 7.2)
//
//   ALUOp | funct            | ALUControl
//   ------+------------------+-----------
//    00   | X                | 010 (add)  -> lw, sw, addi
//    01   | X                | 110 (sub)  -> beq
//    1X   | 100000 (add)     | 010
//    1X   | 100010 (sub)     | 110
//    1X   | 100100 (and)     | 000
//    1X   | 100101 (or)      | 001
//    1X   | 101010 (slt)     | 111
// -----------------------------------------------------------------------------
module aludec(input      [5:0] funct,
              input      [1:0] aluop,
              output reg [2:0] alucontrol);

    always @(*)
        case (aluop)
            2'b00: alucontrol = 3'b010;             // add (lw/sw/addi)
            2'b01: alucontrol = 3'b110;             // sub (beq)
            default: case (funct)                   // instrucoes tipo R
                6'b100000: alucontrol = 3'b010;     // add
                6'b100010: alucontrol = 3'b110;     // sub
                6'b100100: alucontrol = 3'b000;     // and
                6'b100101: alucontrol = 3'b001;     // or
                6'b101010: alucontrol = 3'b111;     // slt
                default:   alucontrol = 3'b010;     // funct nao suportado
                                                    // (livro: 3'bxxx)
            endcase
        endcase

endmodule

`endif // CONTROLLER_V
