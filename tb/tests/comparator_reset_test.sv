`ifndef INC_COMPARATOR_RESET_TEST
`define INC_COMPARATOR_RESET_TEST

class comparator_reset_test extends comparator_base_test;
  `uvm_component_utils(comparator_reset_test)

  extern function new(string name, uvm_component parent);
  extern virtual task main_phase(uvm_phase phase);
endclass

function comparator_reset_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction

task comparator_reset_test::main_phase(uvm_phase phase);
  run_comparator_sequence(phase,
    comparator_reset_sequence::type_id::create({get_full_name(), ".reset_sequence"}));
endtask

`endif // ! INC_COMPARATOR_RESET_TEST

