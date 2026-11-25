`ifndef INC_COMPARATOR_RESET_SEQUENCE
`define INC_COMPARATOR_RESET_SEQUENCE

class comparator_reset_sequence extends comparator_base_sequence;
  `uvm_object_utils(comparator_reset_sequence)

  extern function new(string name = "comparator_reset_sequence");
  extern task body();
  extern local task reset_with_pending_requests(int unsigned request_count,
                                                int unsigned reset_offset,
                                                bit valid_during_reset);
endclass

function comparator_reset_sequence::new(string name = "comparator_reset_sequence");
  super.new(name);
endfunction: new

task comparator_reset_sequence::reset_with_pending_requests(int unsigned request_count,
                                                            int unsigned reset_offset,
                                                            bit valid_during_reset);
  repeat (request_count) begin
    request_cycle(EQUAL);
  end
  idle_cycles(reset_offset - request_count);
  reset_cycle(valid_during_reset);
  request_cycle(GREATER);
  idle_cycles(RESPONSE_LATENCY + 1);
endtask: reset_with_pending_requests

task comparator_reset_sequence::body();
  reset_with_pending_requests(1, 1,                1'b1);
  reset_with_pending_requests(1, RESPONSE_LATENCY, 1'b0);
  reset_with_pending_requests(3, 3,                1'b0);
  reset_with_pending_requests(3, RESPONSE_LATENCY, 1'b1);
endtask: body

`endif // ! INC_COMPARATOR_RESET_SEQUENCE
