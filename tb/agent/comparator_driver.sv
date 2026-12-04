`ifndef INC_COMPARATOR_DRIVER
`define INC_COMPARATOR_DRIVER

class comparator_driver extends uvm_driver #(comparator_item);
  comparator_agent_config cfg;
  virtual comparator_if vif;

  `uvm_component_utils(comparator_driver)

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task reset_phase(uvm_phase phase);
  extern virtual task main_phase(uvm_phase phase);
  extern virtual task drive_item(comparator_item item);
  extern task drive_idle();
endclass

function comparator_driver::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction

function void comparator_driver::build_phase(uvm_phase phase);
  super.build_phase(phase);
  vif = cfg.vif;
endfunction

task comparator_driver::reset_phase(uvm_phase phase);
  super.reset_phase(phase);
  phase.raise_objection(this);
  vif.rst_n <= 1'b0;
  drive_idle();
  phase.drop_objection(this);
endtask

task comparator_driver::main_phase(uvm_phase phase);
  super.main_phase(phase);

  forever begin
    seq_item_port.try_next_item(req);

    if (req == null) begin
      drive_idle();
    end else begin
      drive_item(req);
      seq_item_port.item_done();
    end
    @(negedge vif.clk);
  end
endtask

task comparator_driver::drive_item(comparator_item item);
  vif.rst_n   <= item.rst_n;
  vif.valid_i <= item.valid_i;
  vif.inp_a_i <= item.valid_i ? item.inp_a_i : '0;
  vif.inp_b_i <= item.valid_i ? item.inp_b_i : '0;
endtask

task comparator_driver::drive_idle();
  vif.valid_i <= 1'b0;
  vif.inp_a_i <= '0;
  vif.inp_b_i <= '0;
endtask

`endif // ! INC_COMPARATOR_DRIVER
