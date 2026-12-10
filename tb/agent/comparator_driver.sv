`ifndef INC_COMPARATOR_DRIVER
`define INC_COMPARATOR_DRIVER

class comparator_driver extends uvm_driver #(comparator_item);
  comparator_agent_config cfg;
  virtual comparator_if vif;

  `uvm_component_utils(comparator_driver)

  extern function new(string name, uvm_component parent);
  extern virtual function void build_phase(uvm_phase phase);
  extern virtual task run_phase(uvm_phase phase);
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

task comparator_driver::run_phase(uvm_phase phase);
  seq_item_port.get_next_item(req);

  forever begin
    if (req == null) begin
      drive_idle();
    end else begin
      drive_item(req);
      seq_item_port.item_done();
    end
    @(negedge vif.clk);
    seq_item_port.try_next_item(req);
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

