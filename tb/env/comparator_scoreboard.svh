`ifndef INC_COMPARATOR_SCOREBOARD
`define INC_COMPARATOR_SCOREBOARD

class comparator_scoreboard extends uvm_scoreboard;
  typedef struct {
    longint unsigned due_edge;
    logic            out_o;
  } expected_response_s;

  uvm_analysis_imp #(comparator_sample_s, comparator_scoreboard) analysis_imp;
  local expected_response_s pending_q[$];

  `uvm_component_utils(comparator_scoreboard)

  extern function new(string name, uvm_component parent);
  extern function void build_phase(uvm_phase phase);
  extern function void write(comparator_sample_s sample);
  extern function void check_phase(uvm_phase phase);
endclass

function comparator_scoreboard::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction: new

function void comparator_scoreboard::build_phase(uvm_phase phase);
  super.build_phase(phase);
  analysis_imp = new("analysis_imp", this);
endfunction: build_phase

function void comparator_scoreboard::write(comparator_sample_s sample);
  expected_response_s expected_response;
  bit expected_valid;

  expected_valid = 1'b0;
  if (sample.rst_n === 1'b0) begin
    pending_q.delete();
  end else if (pending_q.size() != 0 && pending_q[0].due_edge == sample.edge_index) begin
    expected_response = pending_q.pop_front();
    expected_valid = 1'b1;
  end

  if (sample.valid_o !== expected_valid) begin
    `uvm_error("CMP_VALID", $sformatf("Edge %0d: valid_o=%b, expected %b (rst_n=%b)",
                                  sample.edge_index, sample.valid_o, expected_valid, sample.rst_n))
  end

  if (expected_valid && sample.out_o !== expected_response.out_o) begin
    `uvm_error("CMP_OUT", $sformatf("Edge %0d: out_o=%b, expected %b",
                                sample.edge_index, sample.out_o, expected_response.out_o))
  end

  if (sample.rst_n === 1'b1 && sample.valid_i === 1'b1) begin
    expected_response.due_edge = sample.edge_index + RESPONSE_LATENCY;
    expected_response.out_o = sample.inp_a_i != sample.inp_b_i;
    pending_q.push_back(expected_response);
  end
endfunction: write

function void comparator_scoreboard::check_phase(uvm_phase phase);
  super.check_phase(phase);
  if (pending_q.size() != 0) begin
    `uvm_error("CMP_PENDING", $sformatf("%0d pending responses at end of test, first due at edge %0d",
                                      pending_q.size(), pending_q[0].due_edge))
  end
endfunction: check_phase

`endif // ! INC_COMPARATOR_SCOREBOARD
