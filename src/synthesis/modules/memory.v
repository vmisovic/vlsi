module memory #(
  parameter FILE_NAME = "mem_init.mif",
  parameter ADDR_WIDTH = 6,
  parameter DATA_WIDTH = 16
)(
  input i_clk,
  input i_rst_n,
  input i_we,
  input [ADDR_WIDTH - 1:0] i_addr,
  input [DATA_WIDTH - 1:0] i_data,
  output reg [DATA_WIDTH - 1:0] o_out
);

  (* ram_init_file = FILE_NAME *) reg [DATA_WIDTH-1:0] r_mem [2**ADDR_WIDTH-1:0];

  always @(posedge i_clk) begin
    if (i_we) begin
      r_mem[i_addr] = i_data;
    end
      o_out <= r_mem[i_addr];
  end

endmodule
