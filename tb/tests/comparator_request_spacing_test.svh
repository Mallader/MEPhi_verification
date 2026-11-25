`ifndef INC_COMPARATOR_REQUEST_SPACING_TEST
`define INC_COMPARATOR_REQUEST_SPACING_TEST

class comparator_request_spacing_test extends comparator_base_test;
  `uvm_component_utils(comparator_request_spacing_test)

  extern function new(string name, uvm_component parent);
  extern protected task run_scenario();
endclass

function comparator_request_spacing_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction: new

task comparator_request_spacing_test::run_scenario();
  comparator_request_spacing_sequence spacing_sequence;

  spacing_sequence = comparator_request_spacing_sequence::type_id::create({get_full_name(), ".spacing_sequence"});
  spacing_sequence.start(env.agent.sequencer);
endtask: run_scenario

`endif // ! INC_COMPARATOR_REQUEST_SPACING_TEST
