`ifndef INC_COMPARATOR_REQUEST_SPACING_TEST
`define INC_COMPARATOR_REQUEST_SPACING_TEST

class comparator_request_spacing_test extends comparator_base_test;
  `uvm_component_utils(comparator_request_spacing_test)

  extern function new(string name, uvm_component parent);
  extern virtual task main_phase(uvm_phase phase);
endclass

function comparator_request_spacing_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction

task comparator_request_spacing_test::main_phase(uvm_phase phase);
  run_comparator_sequence(phase,
    comparator_request_spacing_sequence::type_id::create({get_full_name(), ".spacing_sequence"}));
endtask

`endif // ! INC_COMPARATOR_REQUEST_SPACING_TEST

