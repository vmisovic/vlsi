module bcd(
  input [5:0] i_in,
  output [3:0] o_ones,
  output [3:0] o_tens
);

  assign o_ones = i_in % 10;
  assign o_tens = i_in / 10;

endmodule
