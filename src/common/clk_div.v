module clk_div#(
  parameter DIVISOR = 50_000_000
)(
  input i_clk,
  input i_rst_n,
  output o_out
);
  reg [15:0] r_cnt = 0;
  assign o_out = {r_cnt >= DIVISOR >> 1};

  always @(posedge i_clk, negedge i_rst_n) begin
    if (!i_rst_n)
      r_cnt <= 0;
    else begin
      if (r_cnt < DIVISOR - 1)
        r_cnt <= r_cnt + 1;
      else
        r_cnt <= 0;
    end
  end
endmodule
