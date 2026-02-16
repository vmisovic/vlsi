module ps2(
  input i_clk,
  input i_rst_n,
  input i_ps2_clk,
  input i_ps2_data,
  output [15:0] o_code
);

  wire w_ps2_clk;
  wire w_ps2_data;

  debouncer ps2_clk_deb(
    .i_clk(i_clk),
    .i_rst_n(i_rst_n),
    .i_in(i_ps2_clk),
    .o_out(w_ps2_clk)
  );

  debouncer ps2_data_deb(
    .i_clk(i_clk),
    .i_rst_n(i_rst_n),
    .i_in(i_ps2_data),
    .o_out(w_ps2_data)
  );

  // states
  localparam START = 4'd0;
  localparam DATA0 = 4'd1;
  localparam DATA1 = 4'd2;
  localparam DATA2 = 4'd3;
  localparam DATA3 = 4'd4;
  localparam DATA4 = 4'd5;
  localparam DATA5 = 4'd6;
  localparam DATA6 = 4'd7;
  localparam DATA7 = 4'd8;
  localparam PARITY = 4'd9;
  localparam STOP = 4'd10;

  reg [3:0] r_state = START;
  reg [7:0] r_temp = 0;
  reg [15:0] r_code = 0;
  reg r_parity = 0;

  assign o_code = {r_code};

  always @(posedge w_ps2_clk, negedge i_rst_n) begin
    if (!i_rst_n) begin
      r_state <= START;
      r_code <= 0;
    end else begin
      case (r_state)
        START: begin
          r_temp <= 0;
          r_parity <= 0;
          if (w_ps2_data == 1'b0)
            r_state <= DATA0;
        end
        DATA0, DATA1,
        DATA2, DATA3,
        DATA4, DATA5,
        DATA6, DATA7: begin
          r_temp <= {w_ps2_data, r_temp[7:1]};
          r_parity <= r_parity ^ w_ps2_data;
          r_state <= r_state + 1;
        end
        PARITY: begin
          //if (w_ps2_data != r_parity)
          //  r_state <= START;
          //else
            r_state <= STOP;
        end
        STOP: begin
          if (w_ps2_data == 1'b1)
            r_code <= {r_code[7:0], r_temp};
          r_state <= START;
        end
      endcase
    end
  end

endmodule
