`ifndef INC_COMPARATOR_COVERAGE
`define INC_COMPARATOR_COVERAGE

class comparator_coverage extends uvm_component;
  uvm_analysis_imp #(comparator_sample_item, comparator_coverage) analysis_imp;
  protected bit [RESPONSE_LATENCY - 1:0] pending_requests;

  int unsigned idle_cycles_since_request;
  bit have_previous_request;
  bit single_request_candidate;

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
      bins interior = {[1:MAX_VALUE - 1]};
      bins maximum = {MAX_VALUE};
    }
    operand_b: coverpoint b {
      bins minimum = {0};
      bins interior = {[1:MAX_VALUE - 1]};
      bins maximum = {MAX_VALUE};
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
  extern virtual function void build_phase(uvm_phase phase);
  extern function void write(comparator_sample_item sample);
  extern function void sample_traffic(bit request_accepted, bit in_reset);
  extern function void sample_operands(logic [9:0] a, logic [9:0] b);
endclass

function comparator_coverage::new(string name, uvm_component parent);
  super.new(name, parent);
  operands_cg = new();
  traffic_cg = new();
  reset_cg = new();
endfunction

function void comparator_coverage::build_phase(uvm_phase phase);
  super.build_phase(phase);
  analysis_imp = new("analysis_imp", this);
endfunction

function void comparator_coverage::write(comparator_sample_item sample);
  bit request_accepted;
  bit in_reset;

  request_accepted = sample.rst_n && sample.valid_i;
  in_reset = !sample.rst_n;
  sample_traffic(request_accepted, in_reset);

  if (in_reset) begin
    if (pending_requests != '0) begin
      reset_cg.sample($countones(pending_requests), pending_requests[RESPONSE_LATENCY - 1]);
    end
    pending_requests = '0;
  end else begin
    pending_requests = pending_requests << 1;
    pending_requests[0] = request_accepted;
  end

  if (request_accepted) begin
    sample_operands(sample.inp_a_i, sample.inp_b_i);
  end
endfunction

function void comparator_coverage::sample_traffic(bit request_accepted, bit in_reset);
  bit back_to_back;

  if (!request_accepted) begin
    if (single_request_candidate) begin
      traffic_cg.sample(SINGLE_REQUEST);
      single_request_candidate = 1'b0;
    end
    if (in_reset) begin
      have_previous_request = 1'b0;
      idle_cycles_since_request = 0;
    end else if (have_previous_request && idle_cycles_since_request < RESPONSE_LATENCY) begin
      idle_cycles_since_request++;
    end
    return;
  end

  back_to_back = have_previous_request && idle_cycles_since_request == 0;
  if (have_previous_request) begin
    if (back_to_back) begin
      traffic_cg.sample(BACK_TO_BACK);
    end else if (idle_cycles_since_request < RESPONSE_LATENCY) begin
      traffic_cg.sample(SHORT_PAUSE);
    end else begin
      traffic_cg.sample(LONG_PAUSE);
    end
  end
  single_request_candidate = !back_to_back;
  have_previous_request = 1'b1;
  idle_cycles_since_request = 0;
endfunction

function void comparator_coverage::sample_operands(logic [9:0] a, logic [9:0] b);
  relation_e relation;

  if (a < b) begin
    relation = LESS;
  end else if (a > b) begin
    relation = GREATER;
  end else if (a == b) begin
    relation = EQUAL;
  end else begin
    return;
  end
  operands_cg.sample(a, b, relation);
endfunction

`endif // ! INC_COMPARATOR_COVERAGE

