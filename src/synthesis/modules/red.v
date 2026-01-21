module red(
  input i_clk,
  input i_rst_n,
  input i_in,
  output o_out
);

  reg r_prev = 0;
  reg r_out = 0;

  assign o_out = {r_out};

  always @(posedge i_clk, negedge i_rst_n) begin
    if (!i_rst_n) begin
      r_prev = 0;
      r_out = 0;
    end else begin
      if (!r_prev && i_in)
        r_out = 1;
      else
        r_out = 0;
      r_prev = i_in;
    end
  end
endmodule
