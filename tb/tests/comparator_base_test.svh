`ifndef INC_COMPARATOR_BASE_TEST
`define INC_COMPARATOR_BASE_TEST

class comparator_base_test extends uvm_test;
  comparator_env env;

  `uvm_component_utils(comparator_base_test)

  extern function new(string name, uvm_component parent);
  extern function void build_phase(uvm_phase phase);
  extern task run_phase(uvm_phase phase);
  extern protected virtual function void configure_agent(comparator_agent_config cfg);
  extern protected virtual task run_scenario();
endclass

function comparator_base_test::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction: new

function void comparator_base_test::configure_agent(comparator_agent_config cfg);
endfunction: configure_agent

function void comparator_base_test::build_phase(uvm_phase phase);
  comparator_agent_config cfg;

  super.build_phase(phase);
  cfg = comparator_agent_config::type_id::create({get_full_name(), ".agent_cfg"});
  if (!uvm_config_db#(virtual comparator_if)::get(this, "", "vif", cfg.vif) || cfg.vif == null) begin
    `uvm_fatal("NO_VIF", "Set comparator_if for uvm_test_top before run_test")
  end
  configure_agent(cfg);
  env = comparator_env::type_id::create("env", this);
  env.agent_cfg = cfg;
endfunction: build_phase

task comparator_base_test::run_scenario();
endtask: run_scenario

task comparator_base_test::run_phase(uvm_phase phase);
  comparator_initial_reset_sequence reset_sequence;

  if (env.agent.get_is_active() != UVM_ACTIVE) begin
    `uvm_fatal("CMP_ACTIVE_TEST", "This scenario requires an active agent. Supply run_phase for external stimulus.")
  end
  phase.raise_objection(this);

  reset_sequence = comparator_initial_reset_sequence::type_id::create({get_full_name(), ".reset_sequence"});
  reset_sequence.start(env.agent.sequencer);
  run_scenario();

  // The last item completes on a falling edge before the monitor samples it.
  @(env.agent_cfg.vif.drv_cb);
  phase.drop_objection(this);
endtask: run_phase

`endif // ! INC_COMPARATOR_BASE_TEST
