`ifndef INC_COMPARATOR_TYPEDEFS_PKG
`define INC_COMPARATOR_TYPEDEFS_PKG

package comparator_typedefs_pkg;
  localparam int unsigned RESPONSE_LATENCY = 7;
  localparam bit [9:0] MAX_VALUE = '1;

  typedef enum {ANY_RELATION, LESS, EQUAL, GREATER} relation_e;
  typedef enum {SINGLE_REQUEST, BACK_TO_BACK, SHORT_PAUSE, LONG_PAUSE} traffic_e;

  typedef struct packed {
    bit   valid;
    logic out_o;
  } expected_response_s;
endpackage

`endif // ! INC_COMPARATOR_TYPEDEFS_PKG

