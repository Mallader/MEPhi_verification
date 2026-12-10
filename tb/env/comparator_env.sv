`ifndef INC_COMPARATOR_ENV
`define INC_COMPARATOR_ENV

class comparator_env extends uvm_env;
  comparator_agent_config agent_cfg;
  comparator_agent agent;
  comparator_scoreboard scoreboard;
  comparator_coverage functional_coverage;

  `uvm_component_utils(comparator_env)

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual function void connect_phase(uvm_phase phase);
endclass

function comparator_env::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction

function void comparator_env::build_phase(uvm_phase phase);
  super.build_phase(phase);
  if (agent_cfg == null) begin
    `uvm_fatal(get_full_name(), "NO_AGENT_CFG: Set env.agent_cfg before build_phase")
  end
  uvm_config_db#(comparator_agent_config)::set(this, "agent", "agent_cfg", agent_cfg);
  agent = comparator_agent::type_id::create("agent", this);
  if (agent_cfg.has_scrb) begin
    scoreboard = comparator_scoreboard::type_id::create("scoreboard", this);
  end
  if (agent_cfg.has_coverage) begin
    functional_coverage = comparator_coverage::type_id::create("functional_coverage", this);
  end
endfunction

function void comparator_env::connect_phase(uvm_phase phase);
  super.connect_phase(phase);
  if (agent_cfg.has_scrb) begin
    agent.monitor.analysis_port.connect(scoreboard.analysis_imp);
  end
  if (agent_cfg.has_coverage) begin
    agent.monitor.analysis_port.connect(functional_coverage.analysis_imp);
  end
endfunction

`endif // ! INC_COMPARATOR_ENV

