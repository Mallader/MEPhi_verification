`ifndef INC_COMPARATOR_RELATIONS_TEST
`define INC_COMPARATOR_RELATIONS_TEST

class comparator_relations_test extends comparator_base_test;
  `uvm_component_utils(comparator_relations_test)

  extern function new(string name, uvm_component parent);
  extern protected task run_scenario();
endclass

function comparator_relations_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction: new

task comparator_relations_test::run_scenario();
  comparator_relations_sequence relations_sequence;

  relations_sequence = comparator_relations_sequence::type_id::create({get_full_name(), ".relations_sequence"});
  relations_sequence.start(env.agent.sequencer);
endtask: run_scenario

`endif // ! INC_COMPARATOR_RELATIONS_TEST
