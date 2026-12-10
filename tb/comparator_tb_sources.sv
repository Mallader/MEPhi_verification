`ifdef COMPARATOR_ORIGINAL_RTL
`include "rtl/data_comparator_original.sv"
`else
`include "rtl/data_comparator.sv"
`endif
`include "tb/comparator_if.sv"
`include "tb/comparator_typedefs_pkg.sv"
`include "tb/comparator_pkg.sv"
`include "tb/tb_top.sv"

