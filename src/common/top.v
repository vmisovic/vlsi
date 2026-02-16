module top #(
  parameter DIVISOR = 50_000_000,
  parameter FILE_NAME = "mem_init.mif",
  parameter ADDR_WIDTH = 6,
  parameter DATA_WIDTH = 16
)(
  input clk,
  input [1:0] kbd,
  input [2:0] btn,
  input [9:0] sw,
  output [13:0] mnt,
  output [9:0] led,
  output [27:0] hex
);

  wire new_clk;
  wire rst_n;

  wire bus_we;
  wire [ADDR_WIDTH-1:0] bus_addr;
  wire [DATA_WIDTH-1:0] bus_data;
  wire [DATA_WIDTH-1:0] bus_mem;

  wire [DATA_WIDTH-1:0] cpu_in;
  wire cpu_status;
  wire cpu_control;
  wire [DATA_WIDTH-1:0] cpu_out;
  wire [ADDR_WIDTH-1:0] cpu_pc;
  wire [ADDR_WIDTH-1:0] cpu_sp;

  wire [3:0] bcd_pc_ones;
  wire [3:0] bcd_pc_tens;
  wire [3:0] bcd_sp_ones;
  wire [3:0] bcd_sp_tens;

  wire [6:0] hex_pc_ones;
  wire [6:0] hex_pc_tens;
  wire [6:0] hex_sp_ones;
  wire [6:0] hex_sp_tens;

  assign rst_n = {sw[9]};
  //assign cpu_in = {sw[8:0]};
  assign led = {new_clk, 1'b0, cpu_control, cpu_status, cpu_out[6:0]};
  assign hex = {hex_sp_tens, hex_sp_ones, hex_pc_tens, hex_pc_ones};

  assign ps2_clk = {kbd[0]};
  assign ps2_data = {kbd[1]};
  wire [15:0] scaned_code;
  wire [23:0] colored_code;

  wire vga_hsync;
  wire vga_vsync;
  wire [3:0] vga_red;
  wire [3:0] vga_green;
  wire [3:0] vga_blue;
  assign mnt[13] = vga_hsync;
  assign mnt[12] = vga_vsync;
  assign mnt[11:8] = vga_red;
  assign mnt[7:4] = vga_green;
  assign mnt[3:0] = vga_blue;

  clk_div #(
    .DIVISOR(DIVISOR)
  ) clk_div0 (
    .i_clk(clk),
    .i_rst_n(rst_n),
    .o_out(new_clk)
  );

  memory #(
    .FILE_NAME(FILE_NAME),
    .ADDR_WIDTH(ADDR_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
  ) mem0(
    .i_clk(~clk),
    .i_rst_n(rst_n),
    .i_we(bus_we),
    .i_addr(bus_addr),
    .i_data(bus_data),
    .o_out(bus_mem)
  );

  cpu #(
    .ADDR_WIDTH(ADDR_WIDTH),
    .DATA_WIDTH(DATA_WIDTH)
  ) cpu0(
    .i_clk(new_clk),
    .i_rst_n(rst_n),
    .o_addr(bus_addr),
    .o_data(bus_data),
    .o_we(bus_we),
    .i_mem(bus_mem),
    .i_in(cpu_in),
    .i_control(cpu_control),
    .o_status(cpu_status),
    .o_out(cpu_out),
    .o_pc(cpu_pc),
    .o_sp(cpu_sp)
  );

  bcd bcd_pc(
    .i_in(cpu_pc),
    .o_ones(bcd_pc_ones),
    .o_tens(bcd_pc_tens)
  );

  bcd bcd_sp(
    .i_in(cpu_sp),
    .o_ones(bcd_sp_ones),
    .o_tens(bcd_sp_tens)
  );

  ssd ssd_pc_ones(
    .i_in(bcd_pc_ones),
    .o_out(hex_pc_ones)
  );

  ssd ssd_pc_tens(
    .i_in(bcd_pc_tens),
    .o_out(hex_pc_tens)
  );

  ssd ssd_sp_ones(
    .i_in(bcd_sp_ones),
    .o_out(hex_sp_ones)
  );

  ssd ssd_sp_tens(
    .i_in(bcd_sp_tens),
    .o_out(hex_sp_tens)
  );

  ps2 ps2_controller(
    .i_clk(clk), // works on 50MHz clk
    .i_rst_n(rst_n),
    .i_ps2_clk(ps2_clk),
    .i_ps2_data(ps2_data),
    .o_code(scaned_code)
  );

  scan_codes sc0(
    .i_clk(clk),
    .i_rst_n(rst_n),
    .i_code(scaned_code),
    .i_status(cpu_status),
    .o_control(cpu_control),
    .o_num(cpu_in[3:0])
  );

  color_codes cc0(
    .i_num(cpu_out[5:0]),
    .o_code(colored_code)
  );

  vga vga0(
    .i_clk(clk), // works on 50MHz clk
    .i_rst_n(rst_n),
    .i_code(colored_code),
    .o_hsync(vga_hsync),
    .o_vsync(vga_vsync),
    .o_red(vga_red),
    .o_green(vga_green),
    .o_blue(vga_blue)
  );

endmodule
