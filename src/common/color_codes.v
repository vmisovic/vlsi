module color_codes(
  input [5:0] i_num,
  output [23:0] o_code
);

  wire [3:0] bcd_ones;
  wire [3:0] bcd_tens;

  bcd bcd0(
    .i_in(i_num),
    .o_ones(bcd_ones),
    .o_tens(bcd_tens)
  );

  assign o_code = {code(bcd_tens), code(bcd_ones)};

  function [11:0] code(
    input [3:0] digit
  );
    case (digit)
      4'h0: code = 12'h000; // black
      4'h1: code = 12'hF00; // red
      4'h2: code = 12'hF80; // orange
      4'h3: code = 12'hFF0; // yellow
      4'h4: code = 12'h0F0; // green
      4'h5: code = 12'h0FF; // cyan
      4'h6: code = 12'h08F; // light blue
      4'h7: code = 12'h00F; // blue
      4'h8: code = 12'hF0F; // magenta
      4'h9: code = 12'hFFF; // white
      // unused
      4'ha: code = 12'h000;
      4'hb: code = 12'h000;
      4'hc: code = 12'h000;
      4'hd: code = 12'h000;
      4'he: code = 12'h000;
      4'hf: code = 12'h000;
    endcase
  endfunction

endmodule
