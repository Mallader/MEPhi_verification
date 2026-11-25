`ifndef INC_COMPARATOR_RELATIONS_SEQUENCE
`define INC_COMPARATOR_RELATIONS_SEQUENCE

class comparator_relations_sequence extends comparator_base_sequence;
  `uvm_object_utils(comparator_relations_sequence)

  extern function new(string name = "comparator_relations_sequence");
  extern task body();
endclass

function comparator_relations_sequence::new(string name = "comparator_relations_sequence");
  super.new(name);
endfunction: new

task comparator_relations_sequence::body();
  request_cycle(EQUAL,   MINIMUM,         MINIMUM);
  request_cycle(LESS,    MINIMUM,         MAXIMUM);
  request_cycle(EQUAL,   MAXIMUM,         MAXIMUM);
  request_cycle(GREATER, MAXIMUM,         MINIMUM);
  request_cycle(EQUAL,   NEXT_TO_MINIMUM, NEXT_TO_MINIMUM);
  request_cycle(LESS,    MINIMUM,         NEXT_TO_MINIMUM);
  request_cycle(EQUAL,   NEXT_TO_MAXIMUM, NEXT_TO_MAXIMUM);
  request_cycle(GREATER, NEXT_TO_MINIMUM, MINIMUM);
  request_cycle(EQUAL,   INTERIOR,        INTERIOR);
  request_cycle(LESS,    NEXT_TO_MAXIMUM, MAXIMUM);
  request_cycle(EQUAL,   INTERIOR,        INTERIOR);
  request_cycle(GREATER, MAXIMUM,         NEXT_TO_MAXIMUM);
  request_cycle(EQUAL,   INTERIOR,        INTERIOR);
  request_cycle(LESS,    INTERIOR,        INTERIOR);
  request_cycle(EQUAL,   INTERIOR,        INTERIOR);
  request_cycle(GREATER, INTERIOR,        INTERIOR);
  idle_cycles(RESPONSE_LATENCY + 1);
endtask: body

`endif // ! INC_COMPARATOR_RELATIONS_SEQUENCE
