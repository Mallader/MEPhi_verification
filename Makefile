TEST ?=

BASE_TEST := comparator_base_test
ALL_TESTS := $(BASE_TEST) comparator_relations_test comparator_reset_test \
             comparator_request_spacing_test
TESTS := $(ALL_TESTS)
ifneq ($(strip $(TEST)),)
ifneq ($(words $(TEST)),1)
$(error TEST must name one test)
endif
ifeq ($(filter $(TESTS),$(TEST)),)
$(error Unknown TEST '$(TEST)'. Choose one of $(TESTS))
endif
TESTS := $(strip $(TEST))
endif

.DEFAULT_GOAL := test
.NOTPARALLEL:

RUNS := $(addprefix run-,$(TESTS))
TB_SOURCES := tb/comparator_tb_sources.sv
SEED := 1

ifeq ($(origin RESULTS),undefined)
RESULTS := $(shell mktemp -d /tmp/mephi-xcelium.XXXXXX)
endif
ifeq ($(strip $(RESULTS)),)
$(error Cannot use an empty RESULTS directory)
endif
X_UVMHOME ?= CDNS-1.1d

COVERAGE_RUN := $(TESTS)
ifneq ($(words $(TESTS)),1)
COVERAGE_RUN := merged
IMC_MERGE := merge $(TESTS) -out $(COVERAGE_RUN) -overwrite;
endif

.PHONY: test smoke regression prepare coverage $(RUNS)
test: coverage
	awk -f sim/check_uvm.awk $(foreach name,$(TESTS),"$(RESULTS)/$(name).log")

smoke: CHECK_TESTS := $(BASE_TEST)
regression: CHECK_TESTS := $(ALL_TESTS)
smoke regression: prepare
	@status=0; \
	for name in $(CHECK_TESTS); do \
		printf 'Running %s\n' "$$name"; \
		if $(call run_test,$$name); then \
			awk -f sim/check_uvm.awk "$(RESULTS)/$$name.log" || status=1; \
		else \
			code=$$?; \
			printf 'Simulation failed for %s (exit %s). See %s\n' \
				"$$name" "$$code" "$(RESULTS)/$$name.log" >&2; \
			status=1; \
		fi; \
	done; \
	exit "$$status"

prepare:
	@cat -- "$(TB_SOURCES)" >/dev/null
	mkdir -p "$(RESULTS)"
	@printf 'Results: %s\n' "$(RESULTS)"

define run_test
sh sim/xrun-with-system-ld.sh -64bit -uvm -uvmhome "$(X_UVMHOME)" -sv -timescale 1ns/1ps -top tb_top \
		+incdir+. +incdir+tb "$(TB_SOURCES)" -xmlibdirname "$(RESULTS)/xcelium.d" -logfile "$(RESULTS)/$(1).log" \
		-svseed $(SEED) +UVM_TESTNAME=$(1) -coverage u -covworkdir "$(RESULTS)/cov_work" \
		-covtest $(1) -covoverwrite
endef

$(RUNS): run-%: prepare
	$(call run_test,$*)

coverage: $(RUNS)
	cd "$(RESULTS)" && imc -batch -execcmd "if {[catch {\
		$(IMC_MERGE) \
		load -run $(COVERAGE_RUN); \
		report -detail -all -out coverage.txt -overwrite *\
	} message]} {puts stderr \$$message; exit 1}; exit 0"
	@test -s "$(RESULTS)/coverage.txt" || { \
		printf 'IMC did not create a nonempty report at %s\n' "$(RESULTS)/coverage.txt" >&2; \
		exit 1; \
	}
