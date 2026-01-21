module register #(
  parameter DATA_WIDTH = 16,
  parameter INIT_VALUE = 0
)(
  input i_clk,
  input i_rst_n,
  input i_cl,
  input i_ld,
  input [DATA_WIDTH-1:0] i_in,
  input i_inc,
  input i_dec,
  input i_sr,
  input i_ir,
  input i_sl,
  input i_il,
  output [DATA_WIDTH-1:0] o_out
);
  reg [DATA_WIDTH-1:0] r_out = INIT_VALUE;
  assign o_out = {r_out};

  always @(posedge i_clk, negedge i_rst_n) begin
    if (!i_rst_n)
      r_out <= INIT_VALUE;
    else begin
      if (i_cl) // CLEAR
        r_out <= 0;
      else if (i_ld) // LOAD
        r_out <= i_in;
      else if (i_inc) // INCREMENT
        r_out <= r_out + 1;
      else if (i_dec) // DECREMENT
        r_out <= r_out - 1;
      else if (i_sr) // SHIFT RIGHT
        r_out <= {i_ir, r_out[DATA_WIDTH-1:1]};
      else if (i_sl) // SHIFT LEFT
        r_out <= {r_out[DATA_WIDTH-2:0], i_il};
    end
  end
endmodule
