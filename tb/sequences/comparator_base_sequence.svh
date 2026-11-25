`ifndef INC_COMPARATOR_BASE_SEQUENCE
`define INC_COMPARATOR_BASE_SEQUENCE

class comparator_base_sequence extends uvm_sequence #(comparator_item);
  typedef enum {ANY_RELATION, LESS, EQUAL, GREATER} relation_e;

  typedef struct packed {
    bit [9:0] low;
    bit [9:0] high;
  } operand_range_s;

  localparam operand_range_s ANY_VALUE       = '{10'd0,    10'd1023};
  localparam operand_range_s MINIMUM         = '{10'd0,    10'd0};
  localparam operand_range_s NEXT_TO_MINIMUM = '{10'd1,    10'd1};
  localparam operand_range_s INTERIOR        = '{10'd1,    10'd1022};
  localparam operand_range_s NEXT_TO_MAXIMUM = '{10'd1022, 10'd1022};
  localparam operand_range_s MAXIMUM         = '{10'd1023, 10'd1023};

  `uvm_object_utils(comparator_base_sequence)

  extern function new(string name = "comparator_base_sequence");
  extern local task drive_cycle(bit rst_n, bit valid_i, relation_e relation = ANY_RELATION,
                                operand_range_s a_range = ANY_VALUE, operand_range_s b_range = ANY_VALUE);
  extern task reset_cycle(bit valid_i = 1'b0);
  extern task request_cycle(relation_e relation, operand_range_s a_range = ANY_VALUE,
                            operand_range_s b_range = ANY_VALUE);
  extern task idle_cycles(int unsigned count);
endclass

function comparator_base_sequence::new(string name = "comparator_base_sequence");
  super.new(name);
endfunction: new

task comparator_base_sequence::drive_cycle(bit rst_n, bit valid_i, relation_e relation = ANY_RELATION,
                                            operand_range_s a_range = ANY_VALUE,
                                            operand_range_s b_range = ANY_VALUE);
  comparator_item item;

  item = comparator_item::type_id::create({get_full_name(), ".item"});
  start_item(item);
  item.rst_n = rst_n;
  if (!item.randomize() with {
    valid_i == local::valid_i;
    inp_a_i inside {[local::a_range.low:local::a_range.high]};
    inp_b_i inside {[local::b_range.low:local::b_range.high]};
    if (local::relation == LESS) inp_a_i < inp_b_i;
    if (local::relation == EQUAL) inp_a_i == inp_b_i;
    if (local::relation == GREATER) inp_a_i > inp_b_i;
  }) begin
    `uvm_fatal("CMP_RANDOMIZE", $sformatf("Cannot randomize operands for %s with A in [%0d:%0d], B in [%0d:%0d]",
                                         relation.name(), a_range.low, a_range.high, b_range.low, b_range.high))
  end
  finish_item(item);
endtask: drive_cycle

task comparator_base_sequence::reset_cycle(bit valid_i = 1'b0);
  drive_cycle(1'b0, valid_i, EQUAL);
endtask: reset_cycle

task comparator_base_sequence::request_cycle(relation_e relation, operand_range_s a_range = ANY_VALUE,
                                              operand_range_s b_range = ANY_VALUE);
  drive_cycle(1'b1, 1'b1, relation, a_range, b_range);
endtask: request_cycle

task comparator_base_sequence::idle_cycles(int unsigned count);
  repeat (count) begin
    drive_cycle(1'b1, 1'b0);
  end
endtask: idle_cycles

`endif // ! INC_COMPARATOR_BASE_SEQUENCE
