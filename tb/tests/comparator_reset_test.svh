`ifndef INC_COMPARATOR_RESET_TEST
`define INC_COMPARATOR_RESET_TEST

class comparator_reset_test extends comparator_base_test;
  `uvm_component_utils(comparator_reset_test)

  extern function new(string name, uvm_component parent);
  extern protected task run_scenario();
endclass

function comparator_reset_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction: new

task comparator_reset_test::run_scenario();
  comparator_reset_sequence reset_sequence;

  reset_sequence = comparator_reset_sequence::type_id::create({get_full_name(), ".reset_sequence"});
  reset_sequence.start(env.agent.sequencer);
endtask: run_scenario

`endif // ! INC_COMPARATOR_RESET_TEST
