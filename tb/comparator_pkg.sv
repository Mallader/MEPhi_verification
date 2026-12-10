`ifndef INC_COMPARATOR_PKG
`define INC_COMPARATOR_PKG

`include "uvm_macros.svh"

package comparator_pkg;
  timeunit 1ns;
  timeprecision 1ps;

  import uvm_pkg::*;
  import comparator_typedefs_pkg::*;

  `include "agent/comparator_item.sv"
  `include "agent/comparator_sample_item.sv"
  `include "agent/comparator_agent_config.sv"
  `include "agent/comparator_driver.sv"
  `include "agent/comparator_monitor.sv"
  `include "agent/comparator_agent.sv"
  `include "env/comparator_scoreboard.sv"
  `include "env/comparator_coverage.sv"
  `include "env/comparator_env.sv"
  `include "sequences/comparator_base_sequence.sv"
  `include "sequences/comparator_relations_sequence.sv"
  `include "sequences/comparator_reset_sequence.sv"
  `include "sequences/comparator_request_spacing_sequence.sv"
  `include "tests/comparator_base_test.sv"
  `include "tests/comparator_smoke_test.sv"
  `include "tests/comparator_relations_test.sv"
  `include "tests/comparator_reset_test.sv"
  `include "tests/comparator_request_spacing_test.sv"
endpackage

`endif // ! INC_COMPARATOR_PKG

