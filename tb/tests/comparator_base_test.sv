`ifndef INC_COMPARATOR_BASE_TEST
`define INC_COMPARATOR_BASE_TEST

class comparator_base_test extends uvm_test;
  comparator_agent_config cfg;
  comparator_env env;

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern protected virtual function void configure_agent(comparator_agent_config cfg);
  extern protected task run_comparator_sequence(uvm_phase phase, comparator_base_sequence scenario);
endclass

function comparator_base_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction

function void comparator_base_test::configure_agent(comparator_agent_config cfg);
endfunction

function void comparator_base_test::build_phase(uvm_phase phase);
  super.build_phase(phase);
  cfg = comparator_agent_config::type_id::create({get_full_name(), ".agent_cfg"});
  if (!uvm_config_db#(virtual comparator_if)::get(this, "", "vif", cfg.vif)) begin
    `uvm_fatal(get_full_name(), "NO_VIF: Set comparator_if for uvm_test_top before run_test")
  end
  configure_agent(cfg);
  env = comparator_env::type_id::create("env", this);
  env.agent_cfg = cfg;
endfunction

task comparator_base_test::run_comparator_sequence(uvm_phase phase, comparator_base_sequence scenario);
  if (env.agent.get_is_active() != UVM_ACTIVE) begin
    `uvm_fatal(get_full_name(), "CMP_ACTIVE_TEST: This scenario requires an active agent.")
    return;
  end

  phase.raise_objection(this);
  scenario.start(env.agent.sequencer);
  // The driver acknowledges the last item before the monitor samples it.
  @(negedge env.agent_cfg.vif.clk);
  phase.drop_objection(this);
endtask

`endif // ! INC_COMPARATOR_BASE_TEST

