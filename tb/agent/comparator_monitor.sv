`ifndef INC_COMPARATOR_MONITOR
`define INC_COMPARATOR_MONITOR

class comparator_monitor extends uvm_monitor;
  comparator_agent_config cfg;
  virtual comparator_if vif;
  uvm_analysis_port #(comparator_sample_item) analysis_port;

  `uvm_component_utils(comparator_monitor)

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);
endclass

function comparator_monitor::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction

function void comparator_monitor::build_phase(uvm_phase phase);
  super.build_phase(phase);
  vif = cfg.vif;
  analysis_port = new("analysis_port", this);
endfunction

task comparator_monitor::run_phase(uvm_phase phase);
  forever begin
    comparator_sample_item sample;

    @(posedge vif.clk);
    sample = comparator_sample_item::type_id::create("sample", this);
    sample.rst_n   = vif.rst_n;
    sample.inp_a_i = vif.inp_a_i;
    sample.inp_b_i = vif.inp_b_i;
    sample.valid_i = vif.valid_i;

    // Let the RTL register updates and continuous assignments settle.
    #1ps;
    sample.out_o   = vif.out_o;
    sample.valid_o = vif.valid_o;

    analysis_port.write(sample);
  end
endtask

`endif // ! INC_COMPARATOR_MONITOR

