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
  assign cpu_in = {sw[8:0]};
  assign led = {clk, new_clk, 3'b111, cpu_out[4:0]};
  assign hex = {hex_sp_tens, hex_sp_ones, hex_pc_tens, hex_pc_ones};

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
    .i_clk(new_clk),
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
    .i_we(bus_we),
    .i_mem(bus_mem),
    .i_in(cpu_in),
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

endmodule
