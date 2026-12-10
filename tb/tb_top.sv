`ifndef INC_TB_TOP
`define INC_TB_TOP

module tb_top;
  timeunit 1ns;
  timeprecision 1ps;

  import uvm_pkg::*;
  import comparator_pkg::*;

  logic clk = 1'b0;
  always #5ns clk <= ~clk;

  comparator_if cmp_if(.clk(clk));

  data_comparator dut(
    .clk     (clk),
    .rst_n   (cmp_if.rst_n),
    .inp_a_i (cmp_if.inp_a_i),
    .inp_b_i (cmp_if.inp_b_i),
    .valid_i (cmp_if.valid_i),
    .out_o   (cmp_if.out_o),
    .valid_o (cmp_if.valid_o)
  );

  initial begin
    uvm_config_db#(virtual comparator_if)::set(null, "uvm_test_top", "vif", cmp_if);
    run_test();
  end
endmodule

`endif // ! INC_TB_TOP

