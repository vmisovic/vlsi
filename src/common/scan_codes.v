module scan_codes(
  input i_clk,
  input i_rst_n,
  input [15:0] i_code,
  input i_status,
  output o_control,
  output [3:0] o_num
);

  reg [3:0] r_num = 0;
  reg r_valid = 0;
  assign o_num = {r_num};
  assign o_control = {r_valid};

  localparam BREAK_CODE = 8'hF0;

  // number row key codes
  localparam KEY_0 = 8'h45;
  localparam KEY_1 = 8'h16;
  localparam KEY_2 = 8'h1E;
  localparam KEY_3 = 8'h26;
  localparam KEY_4 = 8'h25;
  localparam KEY_5 = 8'h2E;
  localparam KEY_6 = 8'h36;
  localparam KEY_7 = 8'h3D;
  localparam KEY_8 = 8'h3E;
  localparam KEY_9 = 8'h46;

  // numpad key codes
  localparam KEY_NUM0 = 8'h70;
  localparam KEY_NUM1 = 8'h69;
  localparam KEY_NUM2 = 8'h72;
  localparam KEY_NUM3 = 8'h7A;
  localparam KEY_NUM4 = 8'h6B;
  localparam KEY_NUM5 = 8'h73;
  localparam KEY_NUM6 = 8'h74;
  localparam KEY_NUM7 = 8'h6C;
  localparam KEY_NUM8 = 8'h75;
  localparam KEY_NUM9 = 8'h7D;


  reg r_break_prev = 0;
  wire w_break_detected = (i_code[15:8] == BREAK_CODE);
  wire w_break_rise = w_break_detected & ~r_break_prev;

  always @(posedge i_clk, negedge i_rst_n) begin
    if (!i_rst_n) begin
      r_num <= 0;
      r_valid <= 0;
      r_break_prev <= 0;
    end else begin
      r_break_prev <= w_break_detected;

      if (r_valid && !i_status)
        r_valid <= 0;
      else if (!r_valid && w_break_rise) begin
        r_valid <= 1;
        case (i_code[7:0])
          KEY_0, KEY_NUM0: r_num <= 0;
          KEY_1, KEY_NUM1: r_num <= 1;
          KEY_2, KEY_NUM2: r_num <= 2;
          KEY_3, KEY_NUM3: r_num <= 3;
          KEY_4, KEY_NUM4: r_num <= 4;
          KEY_5, KEY_NUM5: r_num <= 5;
          KEY_6, KEY_NUM6: r_num <= 6;
          KEY_7, KEY_NUM7: r_num <= 7;
          KEY_8, KEY_NUM8: r_num <= 8;
          KEY_9, KEY_NUM9: r_num <= 9;
          default: r_valid <= 0;
        endcase
      end
    end
  end

endmodule
