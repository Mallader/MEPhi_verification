`ifndef INC_COMPARATOR_REQUEST_SPACING_SEQUENCE
`define INC_COMPARATOR_REQUEST_SPACING_SEQUENCE

class comparator_request_spacing_sequence extends comparator_base_sequence;
  `uvm_object_utils(comparator_request_spacing_sequence)

  extern function new(string name = "comparator_request_spacing_sequence");
  extern task body();
endclass

function comparator_request_spacing_sequence::new(string name = "comparator_request_spacing_sequence");
  super.new(name);
endfunction: new

task comparator_request_spacing_sequence::body();
  request_cycle(LESS);
  idle_cycles(RESPONSE_LATENCY + 1);

  request_cycle(EQUAL);
  request_cycle(GREATER);
  request_cycle(EQUAL);
  idle_cycles(1);
  request_cycle(LESS);
  idle_cycles(RESPONSE_LATENCY + 1);
endtask: body

`endif // ! INC_COMPARATOR_REQUEST_SPACING_SEQUENCE
