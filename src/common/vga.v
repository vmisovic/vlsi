module vga(
  input i_clk,
  input i_rst_n,
  input [23:0] i_code,
  output o_hsync,
  output o_vsync,
  output [3:0] o_red,
  output [3:0] o_green,
  output [3:0] o_blue
);

  // pixel counters
  reg [10:0] r_horizontal = 0;
  reg [9:0] r_vertical = 0;

  // colos
  reg [11:0] r_color = 0;
  assign o_red = {r_color[11:8]};
  assign o_green = {r_color[7:4]};
  assign o_blue = {r_color[3:0]};

  // stages lenght
  localparam H_DISPLAY_TIME = 800;
  localparam H_FRONT_PORCH = 56;
  localparam H_SYNC_TIME = 120;
  localparam H_BACK_PORCH = 64;
  localparam H_TOTAL = 1040;

  localparam V_DISPLAY_TIME = 600;
  localparam V_FRONT_PORCH = 37;
  localparam V_SYNC_TIME = 6;
  localparam V_BACK_PORCH = 23;
  localparam V_TOTAL = 666;

  localparam H_SYNC_START = H_DISPLAY_TIME + H_FRONT_PORCH;
  localparam H_SYNC_END = H_SYNC_START + H_SYNC_TIME;
  localparam V_SYNC_START = V_DISPLAY_TIME + V_FRONT_PORCH;
  localparam V_SYNC_END = V_SYNC_START + V_SYNC_TIME;

  assign o_hsync = ((r_horizontal >= H_SYNC_START) && (r_horizontal < H_SYNC_END));
  assign o_vsync = ((r_vertical >= V_SYNC_START) && (r_vertical < V_SYNC_END));

  // counters incremtn logic
  always @(posedge i_clk, negedge i_rst_n) begin
    if (!i_rst_n) begin
      r_horizontal <= 0;
      r_vertical <= 0;
    end else begin
      if (r_horizontal < H_TOTAL)
        r_horizontal <= r_horizontal + 1;
      else begin
        r_horizontal <= 0;
        if (r_vertical < V_TOTAL)
          r_vertical <= r_vertical + 1;
        else
          r_vertical <= 0;
      end
    end
  end

  wire w_visible;
  assign w_visible =
    (r_horizontal < H_DISPLAY_TIME) &&
    (r_vertical < V_DISPLAY_TIME);

  always @(posedge i_clk or negedge i_rst_n) begin
    if (!i_rst_n) begin
      r_color <= 12'h000;
    end else begin
      if (w_visible) begin
        if (r_horizontal < H_DISPLAY_TIME / 2)
          r_color <= i_code[23:12];
        else
          r_color <= i_code[11:0];
      end else
        r_color <= 12'h000;
    end
  end

endmodule
