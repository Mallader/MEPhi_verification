`ifndef INC_COMPARATOR_AGENT_CONFIG
`define INC_COMPARATOR_AGENT_CONFIG

class comparator_agent_config extends uvm_object;
  virtual comparator_if vif;
  uvm_active_passive_enum is_active = UVM_ACTIVE;
  bit has_scrb = 1'b1;
  bit has_coverage = 1'b1;
  bit has_check = 1'b1;

  `uvm_object_utils(comparator_agent_config)

  extern function new(string name = "comparator_agent_config");
endclass

function comparator_agent_config::new(string name = "comparator_agent_config");
  super.new(name);
endfunction

`endif // ! INC_COMPARATOR_AGENT_CONFIG

