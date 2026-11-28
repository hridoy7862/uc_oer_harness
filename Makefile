# Vivado XSIM flow.  make            -> gen keys, compile, elaborate, run, report
#                    make NRAND=100000 run report
WORK    ?= work
KEYFILE ?= $(WORK)/keys.hex
NRAND   ?= 0
EXH     ?= 1
RESULTS ?= $(WORK)/uc_results.csv

all: gen compile elab run report

gen:
	cd scripts && python3 gen_keys.py --outdir ../$(WORK)

compile:
	xvlog -sv -L uvm -i tb -f filelist.f

elab:
	xelab -L uvm -debug typical uc_tb_top -s uc_sim

run:
	xsim uc_sim -R -testplusarg KEYFILE=$(KEYFILE) -testplusarg NRAND=$(NRAND) \
	     -testplusarg EXHAUSTIVE=$(EXH) -testplusarg RESULTS=$(RESULTS)

report:
	python3 scripts/report.py --results $(RESULTS) --labels $(WORK)/keys.labels --expected $(WORK)/expected.csv

clean:
	rm -rf xsim.dir *.log *.jou *.pb webtalk* .Xil $(WORK)

