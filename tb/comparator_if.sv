`ifndef INC_COMPARATOR_IF
`define INC_COMPARATOR_IF

interface comparator_if(input logic clk);
  logic       rst_n;
  logic [9:0] inp_a_i;
  logic [9:0] inp_b_i;
  logic       valid_i;
  logic       out_o;
  logic       valid_o;

  clocking drv_cb @(negedge clk);
    default output #0;
    output rst_n, inp_a_i, inp_b_i, valid_i;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1step;
    input rst_n, inp_a_i, inp_b_i, valid_i;
    input #0 out_o, valid_o;
  endclocking
endinterface

`endif // ! INC_COMPARATOR_IF
