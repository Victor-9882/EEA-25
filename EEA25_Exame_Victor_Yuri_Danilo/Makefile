# =============================================================================
# EEA-25 - Projeto Verilog (Exame) | MIPS ciclo unico na IceSugar Nano
#
#   make sim        -> testbench do livro (secao 7.6.3) no Icarus Verilog
#   make wave       -> abre as formas de onda no GTKWave com a tela pronta (mips.gtkw)
#   make sim_fpga   -> simula a versao que vai para a FPGA (top_fpga.v)
#   make build      -> sintese (yosys) + place & route (nextpnr) + icepack
#   make prog       -> copia o .bin para o disco USB "iCELink" da placa
#   make prog_flash -> o mesmo que "make prog" (nome usado no Laboratorio 01)
#   make clean      -> apaga os arquivos gerados
#
# As ferramentas podem ser trocadas na linha de comando, por exemplo:
#   make build YOSYS=yowasp-yosys NEXTPNR=yowasp-nextpnr-ice40 ICEPACK=yowasp-icepack
# =============================================================================

IVERILOG ?= iverilog
VVP      ?= vvp
GTKWAVE  ?= gtkwave
YOSYS    ?= yosys
NEXTPNR  ?= nextpnr-ice40
ICEPACK  ?= icepack

TOP      = top_fpga
PCF      = top_fpga.pcf
SRCS     = alu.v componentes.v controller.v datapath.v regfile.v mips.v \
           memorias.v top.v top_fpga.v memfile.dat

# Ponto de montagem do disco virtual iCELink (programacao por arrastar e soltar)
ICELINK_DIR = $(shell df 2>/dev/null | grep iCELink | awk '{print $$6}')

.PHONY: all sim wave sim_fpga build prog prog_flash clean

all: sim

# ------------------------------------------------------------------ simulacao
sim: $(SRCS) testbench.v
	$(IVERILOG) -o testbench_sim testbench.v
	$(VVP) -n testbench_sim

wave: sim
	$(GTKWAVE) mips.vcd mips.gtkw &

sim_fpga: $(SRCS) top_fpga_tb.v
	$(IVERILOG) -o top_fpga_sim top_fpga_tb.v
	$(VVP) -n top_fpga_sim

# ------------------------------------------------------------- sintese / FPGA
build: $(TOP).bin

$(TOP).json: $(SRCS)
	$(YOSYS) -p "read_verilog $(TOP).v; synth_ice40 -top $(TOP) -json $@" -l yosys.log -q

$(TOP).asc: $(TOP).json $(PCF)
	$(NEXTPNR) --lp1k --package cm36 --json $< --pcf $(PCF) --asc $@ --freq 12 -l nextpnr.log

$(TOP).bin: $(TOP).asc
	$(ICEPACK) $< $@

prog: $(TOP).bin
	@if [ -d '$(ICELINK_DIR)' ]; then \
	    cp $(TOP).bin '$(ICELINK_DIR)' && echo "Gravado em $(ICELINK_DIR)"; \
	else \
	    echo "iCELink nao encontrado: conecte a placa e monte o disco USB"; exit 1; \
	fi

# Mesmo nome de alvo do Makefile do Laboratorio 01 (wuxx/icesugar-nano)
prog_flash: prog

clean:
	rm -f testbench_sim top_fpga_sim *.vcd *.json *.asc *.bin yosys.log nextpnr.log
