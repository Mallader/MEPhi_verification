`ifndef INC_COMPARATOR_ITEM
`define INC_COMPARATOR_ITEM

class comparator_item extends uvm_sequence_item;

  logic            rst_n = 1'b1;
  rand logic [9:0] inp_a_i;
  rand logic [9:0] inp_b_i;
  logic            valid_i;

  `uvm_object_utils_begin(comparator_item)
    `uvm_field_int(rst_n,   UVM_DEFAULT)
    `uvm_field_int(inp_a_i, UVM_DEFAULT)
    `uvm_field_int(inp_b_i, UVM_DEFAULT)
    `uvm_field_int(valid_i, UVM_DEFAULT)
  `uvm_object_utils_end

  extern function new(string name = "comparator_item");
  extern virtual function string convert2string();
endclass

function comparator_item::new(string name = "comparator_item");
  super.new(name);
endfunction

function string comparator_item::convert2string();
  return $sformatf("rst_n=%b valid_i=%b inp_a_i=0x%03h inp_b_i=0x%03h", rst_n, valid_i, inp_a_i, inp_b_i);
endfunction

`endif // ! INC_COMPARATOR_ITEM
