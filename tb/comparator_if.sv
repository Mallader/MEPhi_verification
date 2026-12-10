`ifndef INC_COMPARATOR_IF
`define INC_COMPARATOR_IF

import uvm_pkg::*;

interface comparator_if(input logic clk);
  logic       rst_n;
  logic [9:0] inp_a_i;
  logic [9:0] inp_b_i;
  logic       valid_i;
  logic       out_o;
  logic       valid_o;

  bit has_check;

  rst_n_known: assert property (@(posedge clk) disable iff (!has_check) !$isunknown(rst_n))
    else uvm_report_fatal("CMP_RST_X", $sformatf("rst_n=%b", $sampled(rst_n)));

  valid_i_known: assert property (@(posedge clk) disable iff (!has_check) rst_n |-> !$isunknown(valid_i))
    else uvm_report_fatal("CMP_VALID_I_X", $sformatf("valid_i=%b", $sampled(valid_i)));

  operands_known: assert property (@(posedge clk) disable iff (!has_check)
    (rst_n && valid_i) |-> !$isunknown({inp_a_i, inp_b_i}))
    else uvm_report_fatal("CMP_OPERAND_X", $sformatf("a=%b b=%b", $sampled(inp_a_i), $sampled(inp_b_i)));
endinterface

`endif // ! INC_COMPARATOR_IF

