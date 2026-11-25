`ifndef INC_COMPARATOR_ITEM
`define INC_COMPARATOR_ITEM

class comparator_item extends uvm_sequence_item;

  bit            rst_n = 1'b1;
  rand bit [9:0] inp_a_i;
  rand bit [9:0] inp_b_i;
  rand bit       valid_i;

  `uvm_object_utils(comparator_item)

  extern function new(string name = "comparator_item");
endclass

function comparator_item::new(string name = "comparator_item");
  super.new(name);
endfunction: new

typedef struct packed {
  longint unsigned edge_index;
  logic            rst_n;
  logic [9:0]      inp_a_i;
  logic [9:0]      inp_b_i;
  logic            valid_i;
  logic            out_o;
  logic            valid_o;
} comparator_sample_s;

`endif // ! INC_COMPARATOR_ITEM
