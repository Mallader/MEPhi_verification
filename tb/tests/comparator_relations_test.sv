`ifndef INC_COMPARATOR_RELATIONS_TEST
`define INC_COMPARATOR_RELATIONS_TEST

class comparator_relations_test extends comparator_base_test;
  `uvm_component_utils(comparator_relations_test)

  extern function new(string name, uvm_component parent);
  extern virtual task main_phase(uvm_phase phase);
endclass

function comparator_relations_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction

task comparator_relations_test::main_phase(uvm_phase phase);
  run_comparator_sequence(phase,
    comparator_relations_sequence::type_id::create({get_full_name(), ".relations_sequence"}));
endtask

`endif // ! INC_COMPARATOR_RELATIONS_TEST

