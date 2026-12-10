TEST ?=
RTL ?= fixed

ifeq ($(RTL),fixed)
RTL_SOURCE := rtl/data_comparator.sv
else ifeq ($(RTL),original)
RTL_SOURCE := rtl/data_comparator_original.sv
RTL_DEFINE := +define+COMPARATOR_ORIGINAL_RTL
else
$(error Unknown RTL '$(RTL)'. Choose fixed or original)
endif

SMOKE_TEST := comparator_smoke_test
ALL_TESTS := $(SMOKE_TEST) comparator_relations_test comparator_reset_test \
             comparator_request_spacing_test
TESTS := $(ALL_TESTS)
ifneq ($(strip $(TEST)),)
ifneq ($(words $(TEST)),1)
$(error TEST must name one test)
endif
ifeq ($(filter $(ALL_TESTS),$(TEST)),)
$(error Unknown TEST '$(TEST)'. Choose one of $(ALL_TESTS))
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
test: CHECK_TESTS := $(TESTS)
smoke: CHECK_TESTS := $(SMOKE_TEST)
regression: CHECK_TESTS := $(ALL_TESTS)
test smoke regression: prepare sim/check_uvm.awk
	@status=0; \
	for name in $(CHECK_TESTS); do \
		printf 'Running %s\n' "$$name"; \
		if $(call run_test,$$name); then \
			if awk -f sim/check_uvm.awk "$(RESULTS)/$$name.log"; then \
				printf '%s: PASS\n' "$$name"; \
			else \
				printf '%s: FAIL\n' "$$name"; \
				status=1; \
			fi; \
		else \
			code=$$?; \
			printf 'Simulation failed for %s (exit %s). See %s\n' \
				"$$name" "$$code" "$(RESULTS)/$$name.log" >&2; \
			status=1; \
		fi; \
	done; \
	exit "$$status"

prepare: $(TB_SOURCES) $(RTL_SOURCE)
	mkdir -p "$(RESULTS)"
	@printf 'Results: %s\n' "$(RESULTS)"

define run_test
rm -f -- "$(RESULTS)/$(1).log" && \
	xrun -64bit -uvm -uvmhome "$(X_UVMHOME)" -sv -timescale 1ns/1ps -top tb_top \
		$(RTL_DEFINE) +incdir+. +incdir+tb "$(TB_SOURCES)" \
		-xmlibdirname "$(RESULTS)/xcelium.d" -logfile "$(RESULTS)/$(1).log" \
		-svseed $(SEED) +UVM_TESTNAME=$(1) -coverage u -covworkdir "$(RESULTS)/cov_work" \
		-covtest $(1) -covoverwrite
endef

$(RUNS): run-%: prepare
	$(call run_test,$*)

coverage: $(RUNS)
	rm -f -- "$(RESULTS)/coverage.txt"
	cd "$(RESULTS)" && imc -batch -execcmd "if {[catch {\
		$(IMC_MERGE) \
		load -run $(COVERAGE_RUN); \
		report -detail -all -out coverage.txt -overwrite *\
	} message]} {puts stderr \$$message; exit 1}; exit 0"
	@test -s "$(RESULTS)/coverage.txt" || { \
		printf 'IMC did not create a nonempty report at %s\n' "$(RESULTS)/coverage.txt" >&2; \
		exit 1; \
	}

