`ifndef INC_COMPARATOR_BASE_SEQUENCE
`define INC_COMPARATOR_BASE_SEQUENCE

class comparator_base_sequence extends uvm_sequence #(comparator_item);
  `uvm_object_utils(comparator_base_sequence)

  extern function new(string name = "comparator_base_sequence");
  extern virtual task body();
  extern virtual task run_stimulus();
  extern task start_cycle(output comparator_item item, input bit rst_n, bit valid_i);
  extern task drive_cycle(bit [9:0] a = '0, bit [9:0] b = '0,
                          bit rst_n = 1'b1, bit valid_i = 1'b1);
  extern task request_cycle(relation_e relation, bit interior_only = 1'b0);
  extern task reset_cycle(bit valid_i = 1'b0);
  extern task idle_cycles(int unsigned count);
endclass

function comparator_base_sequence::new(string name = "comparator_base_sequence");
  super.new(name);
endfunction

task comparator_base_sequence::body();
  reset_cycle();
  idle_cycles(1);
  run_stimulus();
endtask

task comparator_base_sequence::run_stimulus();
endtask

task comparator_base_sequence::start_cycle(output comparator_item item, input bit rst_n, bit valid_i);
  item = comparator_item::type_id::create({get_full_name(), ".item"});
  start_item(item);
  item.rst_n   = rst_n;
  item.valid_i = valid_i;
endtask

task comparator_base_sequence::drive_cycle(bit [9:0] a = '0, bit [9:0] b = '0,
                                            bit rst_n = 1'b1, bit valid_i = 1'b1);
  comparator_item item;

  start_cycle(item, rst_n, valid_i);
  item.inp_a_i = a;
  item.inp_b_i = b;
  finish_item(item);
endtask

task comparator_base_sequence::request_cycle(relation_e relation, bit interior_only = 1'b0);
  comparator_item item;

  start_cycle(item, .rst_n(1'b1), .valid_i(1'b1));
  if (!item.randomize() with {
    if (interior_only) {
      inp_a_i inside {[1:MAX_VALUE - 1]};
      inp_b_i inside {[1:MAX_VALUE - 1]};
    }
    if (relation == LESS) inp_a_i < inp_b_i;
    if (relation == EQUAL) inp_a_i == inp_b_i;
    if (relation == GREATER) inp_a_i > inp_b_i;
  }) begin
    `uvm_fatal(get_full_name(),
               $sformatf("CMP_RANDOMIZE: Cannot randomize operands for %s (interior_only=%0b)",
                         relation.name(), interior_only))
  end
  finish_item(item);
endtask

task comparator_base_sequence::reset_cycle(bit valid_i = 1'b0);
  drive_cycle(.rst_n(1'b0), .valid_i(valid_i));
endtask

task comparator_base_sequence::idle_cycles(int unsigned count);
  repeat (count) begin
    drive_cycle(.valid_i(1'b0));
  end
endtask

`endif // ! INC_COMPARATOR_BASE_SEQUENCE

