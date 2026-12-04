`ifndef INC_COMPARATOR_SAMPLE_ITEM
`define INC_COMPARATOR_SAMPLE_ITEM

class comparator_sample_item extends uvm_sequence_item;
  logic       rst_n;
  logic [9:0] inp_a_i;
  logic [9:0] inp_b_i;
  logic       valid_i;
  logic       out_o;
  logic       valid_o;

  `uvm_object_utils_begin(comparator_sample_item)
    `uvm_field_int(rst_n,   UVM_DEFAULT)
    `uvm_field_int(inp_a_i, UVM_DEFAULT)
    `uvm_field_int(inp_b_i, UVM_DEFAULT)
    `uvm_field_int(valid_i, UVM_DEFAULT)
    `uvm_field_int(out_o,   UVM_DEFAULT)
    `uvm_field_int(valid_o, UVM_DEFAULT)
  `uvm_object_utils_end

  extern function new(string name = "comparator_sample_item");
  extern virtual function string convert2string();
endclass

function comparator_sample_item::new(string name = "comparator_sample_item");
  super.new(name);
endfunction

function string comparator_sample_item::convert2string();
  return $sformatf("rst_n=%b valid_i=%b inp_a_i=0x%03h inp_b_i=0x%03h valid_o=%b out_o=%b",
                   rst_n, valid_i, inp_a_i, inp_b_i, valid_o, out_o);
endfunction

`endif // ! INC_COMPARATOR_SAMPLE_ITEM
