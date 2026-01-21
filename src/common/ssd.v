module ssd(
  input [3:0] i_in,
  output reg [6:0] o_out
);

/*
              ---A---
             |       |
             F       B
             |       |
              ---G---
             |       |
             E       C
             |       |
              ---D---
*/

  reg [6:0] r_out = 0;
  integer i;

  always @(*) begin
    case (i_in)
      //                ABCDEFG
      4'h0: r_out <= 7'b1111110;
      4'h1: r_out <= 7'b0110000;
      4'h2: r_out <= 7'b1101101;
      4'h3: r_out <= 7'b1111001;
      4'h4: r_out <= 7'b0110011;
      4'h5: r_out <= 7'b1011011;
      4'h6: r_out <= 7'b1011111;
      4'h7: r_out <= 7'b1110000;
      4'h8: r_out <= 7'b1111111;
      4'h9: r_out <= 7'b1111011;
      4'ha: r_out <= 7'b1110111;
      4'hb: r_out <= 7'b0011111;
      4'hc: r_out <= 7'b1001110;
      4'hd: r_out <= 7'b0111101;
      4'he: r_out <= 7'b1001111;
      4'hf: r_out <= 7'b1000111;
    endcase

    // ako je A najnizi bit onda treba okrenuti
    for (i = 0; i < 7; i = i + 1)
      o_out[i] <= ~r_out[7 - 1 - i];
end

endmodule
