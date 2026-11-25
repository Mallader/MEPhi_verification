`ifndef INC_COMPARATOR_MONITOR
`define INC_COMPARATOR_MONITOR

class comparator_monitor extends uvm_monitor;
  comparator_agent_config cfg;
  virtual comparator_if vif;
  uvm_analysis_port #(comparator_sample_s) analysis_port;

  `uvm_component_utils(comparator_monitor)

  extern function new(string name, uvm_component parent);
  extern function void build_phase(uvm_phase phase);
  extern task run_phase(uvm_phase phase);
  extern local function void check_inputs(comparator_sample_s sample);
endclass

function comparator_monitor::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction: new

function void comparator_monitor::build_phase(uvm_phase phase);
  super.build_phase(phase);
  vif = cfg.vif;
  analysis_port = new("analysis_port", this);
endfunction: build_phase

function void comparator_monitor::check_inputs(comparator_sample_s sample);
  if ($isunknown(sample.rst_n)) begin
    `uvm_fatal("CMP_RST_X", $sformatf("Edge %0d: rst_n=%b", sample.edge_index, sample.rst_n))
  end
  if (sample.rst_n && $isunknown(sample.valid_i)) begin
    `uvm_fatal("CMP_VALID_I_X", $sformatf("Edge %0d: valid_i=%b", sample.edge_index, sample.valid_i))
  end
  if (sample.rst_n && sample.valid_i && $isunknown({sample.inp_a_i, sample.inp_b_i})) begin
    `uvm_fatal("CMP_OPERAND_X", $sformatf("Edge %0d: a=%b b=%b", sample.edge_index, sample.inp_a_i, sample.inp_b_i))
  end
endfunction: check_inputs

task comparator_monitor::run_phase(uvm_phase phase);
  longint unsigned edge_index = 0;

  forever begin
    comparator_sample_s sample;

    @(vif.mon_cb);
    sample.edge_index = edge_index;
    sample.rst_n      = vif.mon_cb.rst_n;
    sample.inp_a_i    = vif.mon_cb.inp_a_i;
    sample.inp_b_i    = vif.mon_cb.inp_b_i;
    sample.valid_i    = vif.mon_cb.valid_i;
    sample.out_o      = vif.mon_cb.out_o;
    sample.valid_o    = vif.mon_cb.valid_o;
    if (cfg.has_check) begin
      check_inputs(sample);
    end
    analysis_port.write(sample);
    edge_index++;
  end
endtask: run_phase

`endif // ! INC_COMPARATOR_MONITOR
