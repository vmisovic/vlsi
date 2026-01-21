module debouncer(
  input i_clk,
  input i_rst_n,
  input i_in,
  output o_out
);

  reg [2:0] r_cnt = 0;
  reg r_out = 0;
  reg r_prev = 0;

  assign o_out = {r_out};

  always @(posedge i_clk, negedge i_rst_n) begin
    if (!i_rst_n) begin
      r_cnt = 0;
      r_out = 0;
      r_prev = 0;
    end else begin
      if (r_prev == i_in) begin
        if (r_cnt == 3'b111)
          r_out = i_in;
        else
          r_cnt = r_cnt + 1;
      end else begin
        r_cnt = 3'b000;
        r_prev = i_in;
      end
    end
  end
endmodule
