`ifndef INC_COMPARATOR_INITIAL_RESET_SEQUENCE
`define INC_COMPARATOR_INITIAL_RESET_SEQUENCE

class comparator_initial_reset_sequence extends comparator_base_sequence;
  `uvm_object_utils(comparator_initial_reset_sequence)

  extern function new(string name = "comparator_initial_reset_sequence");
  extern task body();
endclass

function comparator_initial_reset_sequence::new(string name = "comparator_initial_reset_sequence");
  super.new(name);
endfunction: new

task comparator_initial_reset_sequence::body();
  reset_cycle();
  idle_cycles(1);
endtask: body

`endif // ! INC_COMPARATOR_INITIAL_RESET_SEQUENCE
