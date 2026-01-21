module memory #(
  parameter FILE_NAME = "mem_init.hex",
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

  reg [DATA_WIDTH-1:0] r_mem [2**ADDR_WIDTH-1:0];

  always @(posedge i_clk) begin
    if (i_we) begin
      r_mem[i_addr] = i_data;
    end
      o_out <= r_mem[i_addr];
  end

  initial begin
    $readmemh(FILE_NAME, r_mem);
  end

  wire [15:0] reg0 = r_mem[0];
  wire [15:0] reg1 = r_mem[1];
  wire [15:0] reg2 = r_mem[2];
  wire [15:0] reg3 = r_mem[3];
  wire [15:0] reg4 = r_mem[4];
  wire [15:0] reg5 = r_mem[5];
  wire [15:0] reg6 = r_mem[6];
  wire [15:0] reg7 = r_mem[7];
  wire [15:0] reg8 = r_mem[8];
  wire [15:0] reg9 = r_mem[9];
  wire [15:0] reg10 = r_mem[10];
  wire [15:0] reg11 = r_mem[11];
  wire [15:0] reg12 = r_mem[12];
  wire [15:0] reg13 = r_mem[13];
  wire [15:0] reg14 = r_mem[14];
  wire [15:0] reg15 = r_mem[15];
  wire [15:0] reg16 = r_mem[16];
  wire [15:0] reg17 = r_mem[17];
  wire [15:0] reg18 = r_mem[18];
  wire [15:0] reg19 = r_mem[19];
  wire [15:0] reg20 = r_mem[20];
  wire [15:0] reg21 = r_mem[21];
  wire [15:0] reg22 = r_mem[22];
  wire [15:0] reg23 = r_mem[23];
  wire [15:0] reg24 = r_mem[24];
  wire [15:0] reg25 = r_mem[25];
  wire [15:0] reg26 = r_mem[26];
  wire [15:0] reg27 = r_mem[27];
  wire [15:0] reg28 = r_mem[28];
  wire [15:0] reg29 = r_mem[29];
  wire [15:0] reg30 = r_mem[30];
  wire [15:0] reg31 = r_mem[31];
  wire [15:0] reg32 = r_mem[32];
  wire [15:0] reg33 = r_mem[33];
  wire [15:0] reg34 = r_mem[34];
  wire [15:0] reg35 = r_mem[35];
  wire [15:0] reg36 = r_mem[36];
  wire [15:0] reg37 = r_mem[37];
  wire [15:0] reg38 = r_mem[38];
  wire [15:0] reg39 = r_mem[39];
  wire [15:0] reg40 = r_mem[40];
  wire [15:0] reg41 = r_mem[41];
  wire [15:0] reg42 = r_mem[42];
  wire [15:0] reg43 = r_mem[43];
  wire [15:0] reg44 = r_mem[44];
  wire [15:0] reg45 = r_mem[45];
  wire [15:0] reg46 = r_mem[46];
  wire [15:0] reg47 = r_mem[47];
  wire [15:0] reg48 = r_mem[48];
  wire [15:0] reg49 = r_mem[49];
  wire [15:0] reg50 = r_mem[50];
  wire [15:0] reg51 = r_mem[51];
  wire [15:0] reg52 = r_mem[52];
  wire [15:0] reg53 = r_mem[53];
  wire [15:0] reg54 = r_mem[54];
  wire [15:0] reg55 = r_mem[55];
  wire [15:0] reg56 = r_mem[56];
  wire [15:0] reg57 = r_mem[57];
  wire [15:0] reg58 = r_mem[58];
  wire [15:0] reg59 = r_mem[59];
  wire [15:0] reg60 = r_mem[60];
  wire [15:0] reg61 = r_mem[61];
  wire [15:0] reg62 = r_mem[62];
  wire [15:0] reg63 = r_mem[63];

endmodule
