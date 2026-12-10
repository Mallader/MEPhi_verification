`ifndef INC_DATA_COMPARATOR
`define INC_DATA_COMPARATOR

module data_comparator(
  input logic       clk,
  input logic       rst_n,
  input logic [9:0] inp_a_i,
  input logic [9:0] inp_b_i,
  input logic       valid_i,
  output logic      out_o,
  output logic      valid_o
);

  logic [7:0] cmp_geq_pipe;
  logic [7:0] cmp_leq_pipe;
  logic [7:0] valid_pipe;

  always_ff @ (posedge clk) begin
    if (!rst_n) begin
      cmp_geq_pipe <= '0;
      cmp_leq_pipe <= '0;
    end else begin
      if (valid_i) begin
        cmp_geq_pipe[0] <= (inp_a_i >= inp_b_i);
        cmp_leq_pipe[0] <= (inp_a_i <= inp_b_i);
      end
      cmp_geq_pipe[7:1] <= cmp_geq_pipe[6:0];
      cmp_leq_pipe[7:1] <= cmp_leq_pipe[6:0];
    end
  end

  always_ff @ (posedge clk) begin
    if (!rst_n) begin
      valid_pipe <= '0;
    end else begin
      if (valid_i) begin
        valid_pipe[0] <= 1'b1;
      end
      valid_pipe[7:1] <= valid_pipe[6:0];
    end
  end

  assign out_o   = cmp_geq_pipe[7] ^ cmp_leq_pipe[7];
  assign valid_o = valid_pipe[7];

endmodule

`endif // ! INC_DATA_COMPARATOR

