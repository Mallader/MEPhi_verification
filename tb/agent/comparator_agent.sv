`ifndef INC_COMPARATOR_AGENT
`define INC_COMPARATOR_AGENT

class comparator_agent extends uvm_agent;
  comparator_agent_config cfg;
  comparator_driver driver;
  comparator_monitor monitor;
  uvm_sequencer #(comparator_item) sequencer;

  `uvm_component_utils(comparator_agent)

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual function void connect_phase(uvm_phase phase);
endclass

function comparator_agent::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction

function void comparator_agent::build_phase(uvm_phase phase);
  super.build_phase(phase);

  if (!uvm_config_db#(comparator_agent_config)::get(this, "", "agent_cfg", cfg) || cfg == null) begin
    `uvm_fatal(get_full_name(), "NO_AGENT_CFG: Configuration object agent_cfg is missing")
  end
  if (cfg.vif == null) begin
    `uvm_fatal(get_full_name(), "NO_VIF: Virtual interface comparator_if is missing from agent_cfg")
  end
  cfg.vif.has_check = cfg.has_check;

  is_active = cfg.is_active;
  monitor = comparator_monitor::type_id::create("monitor", this);
  monitor.cfg = cfg;
  if (get_is_active()) begin
    driver = comparator_driver::type_id::create("driver", this);
    driver.cfg = cfg;
    sequencer = uvm_sequencer#(comparator_item)::type_id::create("sequencer", this);
  end
endfunction

function void comparator_agent::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
  if (get_is_active()) begin
    driver.seq_item_port.connect(sequencer.seq_item_export);
  end
endfunction

`endif // ! INC_COMPARATOR_AGENT

