`ifndef INC_COMPARATOR_COVERAGE
`define INC_COMPARATOR_COVERAGE

class comparator_coverage extends uvm_component;
  typedef enum {LESS, EQUAL, GREATER} relation_e;
  typedef enum {SINGLE_REQUEST, BACK_TO_BACK, SHORT_PAUSE, LONG_PAUSE} traffic_e;

  uvm_analysis_imp #(comparator_sample_s, comparator_coverage) analysis_imp;

  local longint unsigned response_edges_q[$];
  local longint unsigned last_request_edge;
  local bit have_previous_request;
  local bit single_request_candidate;

  covergroup operands_cg with function sample(logic [9:0] a, logic [9:0] b,
                                              relation_e relation);
    option.per_instance = 1;

    comparison: coverpoint relation {
      bins less = {LESS};
      bins equal = {EQUAL};
      bins greater = {GREATER};
    }
    operand_a: coverpoint a {
      bins minimum = {0};
      bins interior = {[1:1022]};
      bins maximum = {1023};
    }
    operand_b: coverpoint b {
      bins minimum = {0};
      bins interior = {[1:1022]};
      bins maximum = {1023};
    }
    comparison_by_operands: cross comparison, operand_a, operand_b {
      ignore_bins impossible_less = binsof(comparison.less) &&
                                    (binsof(operand_a.maximum) || binsof(operand_b.minimum));
      ignore_bins impossible_greater = binsof(comparison.greater) &&
                                       (binsof(operand_a.minimum) || binsof(operand_b.maximum));
      ignore_bins impossible_equal = binsof(comparison.equal) &&
                                     ((binsof(operand_a.minimum) && !binsof(operand_b.minimum)) ||
                                      (binsof(operand_a.interior) && !binsof(operand_b.interior)) ||
                                      (binsof(operand_a.maximum) && !binsof(operand_b.maximum)));
    }
  endgroup

  covergroup traffic_cg with function sample(traffic_e traffic);
    option.per_instance = 1;

    request_pattern: coverpoint traffic {
      bins single_request = {SINGLE_REQUEST};
      bins back_to_back = {BACK_TO_BACK};
      bins short_pause = {SHORT_PAUSE};
      bins long_pause = {LONG_PAUSE};
    }
  endgroup

  covergroup reset_cg with function sample(int unsigned pending_count, bit response_due);
    option.per_instance = 1;

    pending_responses: coverpoint pending_count {
      bins one = {1};
      bins multiple = {[2:RESPONSE_LATENCY]};
    }
    reset_timing: coverpoint response_due {
      bins before_response = {0};
      bins on_response = {1};
    }
    pending_by_timing: cross pending_responses, reset_timing;
  endgroup

  `uvm_component_utils(comparator_coverage)

  extern function new(string name, uvm_component parent);
  extern function void build_phase(uvm_phase phase);
  extern function void write(comparator_sample_s sample);
endclass

function comparator_coverage::new(string name, uvm_component parent);
  super.new(name, parent);
  operands_cg = new();
  traffic_cg = new();
  reset_cg = new();
endfunction: new

function void comparator_coverage::build_phase(uvm_phase phase);
  super.build_phase(phase);
  analysis_imp = new("analysis_imp", this);
endfunction: build_phase

function void comparator_coverage::write(comparator_sample_s sample);
  bit request_accepted;
  bit response_due;
  longint unsigned idle_edges;
  relation_e relation;

  request_accepted = sample.rst_n === 1'b1 && sample.valid_i === 1'b1;
  response_due = response_edges_q.size() != 0 && response_edges_q[0] == sample.edge_index;

  // Confirm an isolated request if the next edge accepts none.
  if (!request_accepted && single_request_candidate) begin
    traffic_cg.sample(SINGLE_REQUEST);
    single_request_candidate = 1'b0;
  end

  // Handle reset before retiring any response due on this edge.
  if (sample.rst_n === 1'b0) begin
    // Record how many responses reset cancels and whether one is due.
    if (response_edges_q.size() != 0) begin
      reset_cg.sample(response_edges_q.size(), response_due);
      response_edges_q.delete();
    end
    have_previous_request = 1'b0;
    return;
  end

  // Retire the expected response independently of valid_o.
  if (response_due) begin
    void'(response_edges_q.pop_front());
  end

  // Skip new-request coverage and scheduling on idle edges.
  if (!request_accepted) begin
    return;
  end

  single_request_candidate = 1'b1;
  // Count the idle edges between requests in the same reset interval.
  if (have_previous_request) begin
    idle_edges = sample.edge_index - last_request_edge - 1;
    // Detect consecutive requests and split pauses at the response latency.
    if (idle_edges == 0) begin
      traffic_cg.sample(BACK_TO_BACK);
      single_request_candidate = 1'b0;
    end else if (idle_edges < RESPONSE_LATENCY) begin
      traffic_cg.sample(SHORT_PAUSE);
    end else begin
      traffic_cg.sample(LONG_PAUSE);
    end
  end
  last_request_edge = sample.edge_index;
  have_previous_request = 1'b1;
  response_edges_q.push_back(sample.edge_index + RESPONSE_LATENCY);

  // Skip operand coverage if either operand contains X or Z.
  if (!$isunknown({sample.inp_a_i, sample.inp_b_i})) begin
    // Derive the comparison result from the input operands.
    if (sample.inp_a_i < sample.inp_b_i) begin
      relation = LESS;
    end else if (sample.inp_a_i > sample.inp_b_i) begin
      relation = GREATER;
    end else begin
      relation = EQUAL;
    end
    operands_cg.sample(sample.inp_a_i, sample.inp_b_i, relation);
  end
endfunction: write

`endif // ! INC_COMPARATOR_COVERAGE
