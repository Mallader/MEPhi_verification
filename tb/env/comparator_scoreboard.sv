`ifndef INC_COMPARATOR_SCOREBOARD
`define INC_COMPARATOR_SCOREBOARD

class comparator_scoreboard extends uvm_scoreboard;
  uvm_analysis_imp #(comparator_sample_item, comparator_scoreboard) analysis_imp;
  protected expected_response_s pending[RESPONSE_LATENCY] = '{default: '0};
  int unsigned pending_responses = 0;
  int unsigned accepted_requests = 0;
  int unsigned checked_responses = 0;
  int unsigned cancelled_responses = 0;
  int unsigned valid_mismatches = 0;
  int unsigned output_mismatches = 0;

  `uvm_component_utils(comparator_scoreboard)

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern function void write(comparator_sample_item sample);
  extern virtual function void check_phase(uvm_phase phase);
  extern virtual function void report_phase(uvm_phase phase);
endclass

function comparator_scoreboard::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction

function void comparator_scoreboard::build_phase(uvm_phase phase);
  super.build_phase(phase);
  analysis_imp = new("analysis_imp", this);
endfunction

function void comparator_scoreboard::write(comparator_sample_item sample);
  expected_response_s expected;
  bit request_accepted;

  request_accepted = sample.rst_n && sample.valid_i;
  if (!sample.rst_n) begin
    expected = '0;
    cancelled_responses += pending_responses;
    pending = '{default: '0};
  end else begin
    expected = pending[RESPONSE_LATENCY - 1];
    for (int i = RESPONSE_LATENCY - 1; i > 0; i--) begin
      pending[i] = pending[i - 1];
    end
    pending[0].valid = request_accepted;
    pending[0].out_o = sample.inp_a_i != sample.inp_b_i;
  end

  accepted_requests += request_accepted;
  checked_responses += expected.valid;
  pending_responses = pending.sum() with (int'(item.valid));

  if (sample.valid_o !== expected.valid) begin
    valid_mismatches++;
    `uvm_error(get_full_name(), $sformatf("CMP_VALID: valid_o=%b, expected %b (rst_n=%b)",
                                         sample.valid_o, expected.valid, sample.rst_n))
  end

  if (expected.valid && sample.out_o !== expected.out_o) begin
    output_mismatches++;
    `uvm_error(get_full_name(), $sformatf("CMP_OUT: out_o=%b, expected %b",
                                         sample.out_o, expected.out_o))
  end
endfunction

function void comparator_scoreboard::check_phase(uvm_phase phase);
  super.check_phase(phase);
  if (pending_responses != 0) begin
    `uvm_error(get_full_name(), $sformatf("CMP_PENDING: %0d pending responses at end of test",
                                         pending_responses))
  end
endfunction

function void comparator_scoreboard::report_phase(uvm_phase phase);
  super.report_phase(phase);
  `uvm_info(get_full_name(),
            $sformatf({"Requests accepted=%0d, responses checked=%0d, cancelled=%0d, pending=%0d, ",
                       "valid_o mismatches=%0d, out_o mismatches=%0d"},
                      accepted_requests, checked_responses, cancelled_responses, pending_responses,
                      valid_mismatches, output_mismatches), UVM_LOW)
endfunction

`endif // ! INC_COMPARATOR_SCOREBOARD

