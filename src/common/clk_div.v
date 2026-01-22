module clk_div #(
  parameter integer DIVISOR = 50_000_000
)(
  input  wire i_clk,
  input  wire i_rst_n,
  output reg  o_out
);

  localparam CNT_WIDTH = $clog2(DIVISOR);
  reg [CNT_WIDTH-1:0] r_cnt;

  always @(posedge i_clk or negedge i_rst_n) begin
    if (!i_rst_n) begin
      r_cnt <= 0;
      o_out <= 1'b0;
    end else begin
      if (r_cnt == DIVISOR-1) begin
        r_cnt <= 0;
        o_out <= ~o_out;
      end else begin
        r_cnt <= r_cnt + 1'b1;
      end
    end
  end

endmodule
