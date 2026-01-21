module alu #(
  parameter DATA_WIDTH = 16
)(
  input   [2:0] i_oc,
  input   [DATA_WIDTH-1:0] i_a,
  input   [DATA_WIDTH-1:0] i_b,
  output  [DATA_WIDTH-1:0] o_f
);
  reg [DATA_WIDTH-1:0] r_f = 0;
  assign o_f = {r_f};

  always @(*) begin
    case (i_oc)
      3'b000: r_f <= i_a + i_b; // ADD
      3'b001: r_f <= i_a - i_b; // SUB
      3'b010: r_f <= i_a * i_b; // MUL
      3'b011: r_f <= i_a / i_b; // DIV
      3'b100: r_f <= ~i_a;      // NOT
      3'b101: r_f <= i_a ^ i_b; // XOR
      3'b110: r_f <= i_a | i_b; // OR
      3'b111: r_f <= i_a & i_b; // AND
    endcase
  end

endmodule
