`ifndef INC_COMPARATOR_PKG
`define INC_COMPARATOR_PKG

package comparator_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  localparam int unsigned RESPONSE_LATENCY = 7;

  `include "agent/comparator_item.svh"
  `include "agent/comparator_agent_config.svh"
  `include "agent/comparator_driver.svh"
  `include "agent/comparator_monitor.svh"
  `include "agent/comparator_agent.svh"
  `include "env/comparator_scoreboard.svh"
  `include "env/comparator_coverage.svh"
  `include "env/comparator_env.svh"
  `include "sequences/comparator_base_sequence.svh"
  `include "sequences/comparator_initial_reset_sequence.svh"
  `include "sequences/comparator_relations_sequence.svh"
  `include "sequences/comparator_reset_sequence.svh"
  `include "sequences/comparator_request_spacing_sequence.svh"
  `include "tests/comparator_base_test.svh"
  `include "tests/comparator_relations_test.svh"
  `include "tests/comparator_reset_test.svh"
  `include "tests/comparator_request_spacing_test.svh"
endpackage

`endif // ! INC_COMPARATOR_PKG
