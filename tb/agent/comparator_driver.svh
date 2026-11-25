`ifndef INC_COMPARATOR_DRIVER
`define INC_COMPARATOR_DRIVER

class comparator_driver extends uvm_driver #(comparator_item);
  comparator_agent_config cfg;
  virtual comparator_if vif;

  `uvm_component_utils(comparator_driver)

  extern function new(string name, uvm_component parent);
  extern function void build_phase(uvm_phase phase);
  extern task run_phase(uvm_phase phase);
endclass

function comparator_driver::new(string name, uvm_component parent);
  super.new(name, parent);
endfunction: new

function void comparator_driver::build_phase(uvm_phase phase);
  super.build_phase(phase);
  vif = cfg.vif;
endfunction: build_phase

task comparator_driver::run_phase(uvm_phase phase);
  // Assert reset before the first rising edge. Clocked driving starts on the falling edge.
  vif.rst_n = 1'b0;
  vif.valid_i = 1'b0;
  forever begin
    @(vif.drv_cb);
    seq_item_port.try_next_item(req);

    if (req == null) begin
      vif.drv_cb.valid_i <= 1'b0;
      vif.drv_cb.inp_a_i <= 'x;
      vif.drv_cb.inp_b_i <= 'x;
    end else begin
      vif.drv_cb.rst_n   <= req.rst_n;
      vif.drv_cb.inp_a_i <= req.valid_i ? req.inp_a_i : 'x;
      vif.drv_cb.inp_b_i <= req.valid_i ? req.inp_b_i : 'x;
      vif.drv_cb.valid_i <= req.valid_i;
      seq_item_port.item_done();
    end
  end
endtask: run_phase

`endif // ! INC_COMPARATOR_DRIVER
