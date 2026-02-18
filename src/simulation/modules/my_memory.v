module my_memory #(
  parameter ADDR_WIDTH = 6,
  parameter DATA_WIDTH = 16
)(
  input i_clk,
  input i_rst_n,
  input i_we,
  input [ADDR_WIDTH-1:0] i_addr,
  input [DATA_WIDTH-1:0] i_data,
  output [DATA_WIDTH-1:0] o_out
);

  reg [DATA_WIDTH-1:0] r_mem [2**ADDR_WIDTH-1:0];

  assign o_out = {r_mem[i_addr]};

  integer i;

  always @(posedge i_clk, negedge i_rst_n) begin
    if (!i_rst_n) begin
      for (i = 0; i < 2**ADDR_WIDTH; i = i + 1)
        r_mem[i] <= '0;
      r_mem[1] <= 16'b0000_0000_0000_1111;
      r_mem[2] <= 16'b0000_0000_0000_0111;
      r_mem[3] <= 16'b0011_0000_0000_0010;
      r_mem[7] <= 16'b0000_1111_0000_0001;
      r_mem[8] <= 16'b0001_1001_1010_0011;
      r_mem[9] <= 16'b1111_0000_0000_0000;
      r_mem[15] <= 16'b1010_1010_1010_1010;

      r_mem[ 8] <= 16'h7101; // IN A          A = 4
      r_mem[ 9] <= 16'h8101; // OUT A         8
      r_mem[10] <= 16'h7201; // IN B          A = 4
      r_mem[11] <= 16'h8201; // OUT B         8
      r_mem[12] <= 16'h9012; // BEQ 32
      r_mem[13] <= 16'h0020;
      r_mem[14] <= 16'h6100; // POP A
      r_mem[15] <= 16'hc000; // JMP 32
      r_mem[16] <= 16'hc020;
      r_mem[32] <= 16'hF000; // STOP
      r_mem[63] <= 16'h5555;
      //r_mem[10] <= 16'h0210; // MOV B, A      B = 8
      //r_mem[11] <= 16'h1312; // ADD C, A, B   C = 8 + 8 = 16
      //r_mem[12] <= 16'h8301; // OUT C         16
      //r_mem[13] <= 16'h7401; // IN D          D = 9
      //r_mem[14] <= 16'h2334; // SUB C, C, D   C = 16 – 9 = 7
      //r_mem[15] <= 16'h0530; // MOV E, C      E = 7
      //r_mem[16] <= 16'h8501; // OUT E         7
      //r_mem[17] <= 16'h7301; // IN C          C = 3
      //r_mem[18] <= 16'h3553; // MUL E, E, C   E = 7 * 3 = 21
      //r_mem[19] <= 16'h8501; // OUT E         21
      //r_mem[20] <= 16'hF000;
    end else begin
      if (i_we)
        r_mem[i_addr] <= i_data;
    end
  end
endmodule
