`ifndef INC_COMPARATOR_RELATIONS_SEQUENCE
`define INC_COMPARATOR_RELATIONS_SEQUENCE

class comparator_relations_sequence extends comparator_base_sequence;
  `uvm_object_utils(comparator_relations_sequence)

  extern function new(string name = "comparator_relations_sequence");
  extern virtual task run_stimulus();
endclass

function comparator_relations_sequence::new(string name = "comparator_relations_sequence");
  super.new(name);
endfunction

task comparator_relations_sequence::run_stimulus();
  bit [9:0] boundaries[2] = '{0, MAX_VALUE};
  bit [9:0] neighbors[2] = '{1, MAX_VALUE - 1};
  relation_e relations[3] = '{LESS, EQUAL, GREATER};

  foreach (boundaries[i]) begin
    foreach (boundaries[j]) begin
      drive_cycle(boundaries[i], boundaries[j]);
    end
    drive_cycle(boundaries[i], neighbors[i]);
    drive_cycle(neighbors[i], boundaries[i]);
  end

  repeat (128) begin
    request_cycle(relations[$urandom_range($size(relations) - 1)], .interior_only(1'b1));
  end
  idle_cycles(RESPONSE_LATENCY + 1);
endtask

`endif // ! INC_COMPARATOR_RELATIONS_SEQUENCE

