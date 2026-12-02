# EEA-25 — Projeto Verilog (Exame): MIPS de ciclo único na IceSugar Nano

Processador MIPS de ciclo único (Harris & Harris, *Digital Design and Computer
Architecture*, Capítulo 7) traduzido para Verilog, validado com o testbench da
seção 7.6.3 e sintetizado para a FPGA IceSugar Nano (iCE40LP1K-CM36).

**Instruções suportadas:** `add`, `sub`, `and`, `or`, `slt` (tipo R), `lw`, `sw`,
`beq`, `addi` e `j`.

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| `mips.v` | Processador: unidade de controle + datapath (HDL Example 7.1) |
| `controller.v` | Controle: `maindec`, `aludec` e lógica do desvio (HDL Examples 7.2–7.4) |
| `datapath.v` | Datapath completo, com `j` e `addi` (HDL Example 7.5) |
| `regfile.v` | Banco de registradores 32 × 32 bits (HDL Example 7.6) |
| `alu.v` | ULA de 32 bits |
| `componentes.v` | Somador, `sl2`, extensão de sinal, flip-flop, mux 2:1 (HDL Examples 7.7–7.11) |
| `memorias.v` | Memórias de instruções e de dados (HDL Examples 7.14–7.15) |
| `memfile.dat` | Programa de teste (Figuras 7.60/7.61), completado com zeros até 64 palavras |
| `top.v` | Topo da simulação: processador + memórias (HDL Example 7.13) |
| `testbench.v` | Testbench do livro (seção 7.6.3), adaptado para Verilog |
| `top_fpga.v` | Topo da FPGA: divisor de clock, reset, LED e saídas de depuração |
| `top_fpga_tb.v` | Testbench da versão FPGA (simula o que vai para a placa) |
| `top_fpga.pcf` | Pinagem da IceSugar Nano |
| `mips.gtkw` | Tela pronta do GTKWave para o testbench do livro |
| `EXPLICACAO.md` | Guia do código: onde cada parte está no livro, sinais, testbench e GTKWave |
| `Makefile` | Atalhos para simular, sintetizar e gravar na placa |

## Ferramentas (Linux)

- **Simulação:** Icarus Verilog (`iverilog`, `vvp`) e GTKWave (opcional).
- **Síntese:** Yosys, nextpnr-ice40 e IceStorm (`icepack`).
- **Gravação:** cópia para o drive USB do iCELink ou `icesprog`.

No Ubuntu/Debian:

```bash
sudo apt install make iverilog gtkwave yosys nextpnr-ice40 fpga-icestorm
```

Outra opção é o [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build),
que traz todas as ferramentas acima num só pacote.

> **Importante:** rode todos os comandos **dentro desta pasta**. Os arquivos se
> incluem entre si com `` `include `` e a memória de instruções lê
> `memfile.dat` pelo caminho relativo.

## Uso rápido (Makefile)

| Comando | O que faz |
|---|---|
| `make sim` (ou só `make`) | Simula o processador com o testbench do livro |
| `make wave` | Roda `make sim` e abre as formas de onda no GTKWave com a tela pronta (`mips.gtkw`) |
| `make sim_fpga` | Simula a versão que vai para a FPGA |
| `make build` | Síntese, posicionamento/roteamento e geração de `top_fpga.bin` |
| `make prog` | Gera o bitstream (se preciso) e copia para o drive `iCELink` |
| `make prog_flash` | O mesmo que `make prog` (nome usado no Laboratório 01) |
| `make clean` | Apaga os arquivos gerados |

Se as ferramentas tiverem outros nomes, troque-as na linha de comando. Por
exemplo:

```bash
make build YOSYS=yowasp-yosys NEXTPNR=yowasp-nextpnr-ice40 ICEPACK=yowasp-icepack
```

As seções abaixo detalham cada etapa e mostram também os comandos manuais,
para quem não quiser usar o `make`.

## 1. Simulação com o testbench do livro

```bash
make sim
```

Ou manualmente (compile apenas o testbench, porque ele já inclui os outros
arquivos):

```bash
iverilog -I . -o testbench.vvp testbench.v
vvp testbench.vvp
```

A saída mostra uma linha por instrução executada (PC, instrução, escrita em
registrador ou memória, desvio tomado) e termina assim:

```
Verificacao do estado final:
  ok  : $2 = 7
  ok  : $3 = 12
  ok  : $4 = 1
  ok  : $5 = 11
  ok  : $7 = 7
  ok  : mem[80] = 7
  ok  : n_inst = 16
Simulation succeeded
```

Além da verificação do livro (escrever 7 no endereço 84), o testbench confere:

- a sequência de PCs: o primeiro `beq` não é tomado, o segundo é tomado e o `j` salta, então
  as instruções em `0x24` e `0x40` nunca executam;
- os valores finais dos registradores e da memória;
- um timeout de 2000 ns.

Para ver as formas de onda com os sinais já organizados (busca, decodificação,
ULA, escrita, memória, próximo PC e registradores):

```bash
make wave          # ou, depois de simular: gtkwave mips.vcd mips.gtkw
```

O roteiro para explicar cada instrução no GTKWave está na seção 9 do
`EXPLICACAO.md`.

## 2. Simulação da versão para FPGA (opcional)

Simula exatamente o que vai para a placa: memórias em RAM de bloco com leitura
registrada, divisor de clock e power-on reset. O divisor é reduzido para a
simulação ser rápida.

```bash
make sim_fpga
```

Ou manualmente:

```bash
iverilog -I . -o top_fpga_tb.vvp top_fpga_tb.v
vvp top_fpga_tb.vvp
```

Resultado esperado: as duas escritas `sw` (endereços 80 e 84), os `ok` dos
registradores e do LED, e a linha `FPGA simulation succeeded`. As formas de
onda ficam em `top_fpga.vcd`.

## 3. Síntese para a IceSugar Nano

```bash
make build
```

Os relatórios ficam em `yosys.log` e `nextpnr.log`. Ou manualmente:

```bash
# Síntese lógica
yosys -p "synth_ice40 -top top_fpga -json top_fpga.json" top_fpga.v

# Posicionamento e roteamento (iCE40LP1K, encapsulamento CM36, clock de 12 MHz)
nextpnr-ice40 --lp1k --package cm36 --freq 12 \
              --json top_fpga.json --pcf top_fpga.pcf --asc top_fpga.asc

# Geração do bitstream
icepack top_fpga.asc top_fpga.bin
```

Ao final, o `nextpnr-ice40` mostra a ocupação da FPGA em *Device utilisation*.
Confira as linhas `ICESTORM_LC` (de 1280 células lógicas) e `ICESTORM_RAM`
(de 16 blocos de RAM).

**Por que a versão FPGA é diferente da simulação:** o iCE40LP1K tem só 1280
células lógicas, poucas para um banco de 32 × 32 flip-flops. Por isso o banco de
registradores e a memória de dados ficam na RAM em bloco (`SYNC_MEM = 1`), que
só permite leitura registrada. A leitura usa o clock de 12 MHz, muito mais
rápido que o clock do processador, então do ponto de vista do processador ela
funciona como uma leitura combinacional. Detalhes nos comentários de `regfile.v`.

## 4. Gravação na placa

Ligue a IceSugar Nano na USB. O iCELink aparece como um pendrive chamado
`iCELink`. Com o drive montado, grave com:

```bash
make prog
```

Ou copie o bitstream para ele manualmente, pelo gerenciador de arquivos ou pelo
terminal:

```bash
cp top_fpga.bin /media/$USER/iCELink/
```

Ou use o `icesprog` (do repositório
[wuxx/icesugar](https://github.com/wuxx/icesugar)):

```bash
icesprog top_fpga.bin
```

A FPGA é reconfigurada logo após a cópia e o programa começa a rodar sozinho
(power-on reset).

## 5. Como interpretar a placa

O processador roda a cerca de **2,9 Hz** (12 MHz / 2²²), então dá para
acompanhar cada instrução.

| LED da placa | Significado |
|---|---|
| Piscando (~2,9 Hz) | Programa rodando, no ritmo do clock do processador |
| **Aceso fixo** | **Sucesso:** o `sw` final escreveu 7 no endereço 84 (cerca de 6 s após ligar) |
| Apagado fixo | Falha: escrita num endereço diferente de 80 ou 84 |

Depois do último `sw` o processador segue executando posições zeradas da
memória (`nop`) e o programa recomeça do início. O LED de sucesso continua aceso.

**Reiniciar:** encoste o pino `rst_n` (E2, no PMOD) no GND. Ele tem pull-up
interno e pode ficar desconectado no uso normal.

**Saídas de depuração no PMOD** (para LEDs externos ou analisador lógico):

| Sinal | Pino | Significado |
|---|---|---|
| `dbg[0]` | B4 | PC[2] |
| `dbg[1]` | C6 | PC[3] |
| `dbg[2]` | B5 | PC[4] |
| `dbg[3]` | E3 | PC[5] |
| `dbg[4]` | E1 | PC[6] |
| `dbg[5]` | C2 | PC[7] |
| `dbg[6]` | B1 | `memwrite` (acende nos dois `sw`) |
| `dbg[7]` | A1 | sucesso |

`dbg[5:0]` é o índice da instrução em execução (PC / 4). Por exemplo, a última
instrução do programa (`sw` em `0x44`) aparece como 17 (`010001`).

## Programa de teste (`memfile.dat`)

| Endereço | Instrução | Código |
|---|---|---|
| 0x00 | `addi $2, $0, 5` | `20020005` |
| 0x04 | `addi $3, $0, 12` | `2003000c` |
| 0x08 | `addi $7, $3, -9` | `2067fff7` |
| 0x0c | `or $4, $7, $2` | `00e22025` |
| 0x10 | `and $5, $3, $4` | `00642824` |
| 0x14 | `add $5, $5, $4` | `00a42820` |
| 0x18 | `beq $5, $7, end` (não tomado) | `10a7000a` |
| 0x1c | `slt $4, $3, $4` | `0064202a` |
| 0x20 | `beq $4, $0, around` (tomado) | `10800001` |
| 0x24 | `addi $5, $0, 0` (pulada) | `20050000` |
| 0x28 | `around: slt $4, $7, $2` | `00e2202a` |
| 0x2c | `add $7, $4, $5` | `00853820` |
| 0x30 | `sub $7, $7, $2` | `00e23822` |
| 0x34 | `sw $7, 68($3)` | `ac670044` |
| 0x38 | `lw $2, 80($0)` | `8c020050` |
| 0x3c | `j end` | `08000011` |
| 0x40 | `addi $2, $0, 1` (pulada) | `20020001` |
| 0x44 | `end: sw $2, 84($0)` | `ac020054` |

## Autores

Victor, Yuri e Danilo — EEA-25, ITA.
