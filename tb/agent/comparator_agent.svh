`ifndef INC_COMPARATOR_AGENT
`define INC_COMPARATOR_AGENT

class comparator_agent extends uvm_agent;
  comparator_agent_config cfg;
  comparator_driver driver;
  comparator_monitor monitor;
  uvm_sequencer #(comparator_item) sequencer;
  uvm_analysis_port #(comparator_sample_s) analysis_port;

  `uvm_component_utils(comparator_agent)

  extern function new(string name, uvm_component parent);
  extern function void build_phase(uvm_phase phase);
  extern function void connect_phase(uvm_phase phase);
endclass

function comparator_agent::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction: new

function void comparator_agent::build_phase(uvm_phase phase);
  super.build_phase(phase);

  if (!uvm_config_db#(comparator_agent_config)::get(this, "", "agent_cfg", cfg) || cfg == null) begin
    `uvm_fatal("NO_AGENT_CFG", "Configuration object agent_cfg is missing")
  end
  if (cfg.vif == null) begin
    `uvm_fatal("NO_VIF", "Virtual interface comparator_if is missing from agent_cfg")
  end

  analysis_port = new("analysis_port", this);
  is_active = cfg.is_active;
  monitor = comparator_monitor::type_id::create("monitor", this);
  monitor.cfg = cfg;
  if (get_is_active() == UVM_ACTIVE) begin
    driver = comparator_driver::type_id::create("driver", this);
    driver.cfg = cfg;
    sequencer = uvm_sequencer#(comparator_item)::type_id::create("sequencer", this);
  end
endfunction: build_phase

function void comparator_agent::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
  if (get_is_active() == UVM_ACTIVE) begin
    driver.seq_item_port.connect(sequencer.seq_item_export);
  end
  monitor.analysis_port.connect(analysis_port);
endfunction: connect_phase

`endif // ! INC_COMPARATOR_AGENT
