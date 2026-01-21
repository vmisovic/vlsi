module my_po1_test;

  reg rst_n = 0;

  reg [2:0] oc;
  reg [3:0] a, b;
  wire [3:0] f;

  alu #(
    .DATA_WIDTH(4)
  ) alu0(
    .i_oc(oc),
    .i_a(a),
    .i_b(b),
    .o_f(f)
  );

  reg clk = 0;
  reg cl;
  reg ld;
  reg [3:0] value;
  reg insert;
  reg inc;
  reg dec;
  reg sl;
  reg sr;
  wire [3:0] out;

  // period is 20
  always #10 clk = ~clk;

  register #(
    .DATA_WIDTH(4)
  ) r0(
    .i_clk(clk),
    .i_rst_n(rst_n),
    .i_cl(cl),
    .i_ld(ld),
    .i_in(value),
    .i_inc(inc),
    .i_dec(dec),
    .i_sr(sr),
    .i_ir(insert),
    .i_sl(sl),
    .i_il(insert),
    .o_out(out)
  );

  reg we;
  reg [5:0] addr;
  reg [7:0] data;
  wire [7:0] mem_out;

  memory m0(
    .i_clk(clk),
    .i_rst_n(rst_n),
    .i_we(we),
    .i_addr(addr),
    .i_data(data),
    .o_out(mem_out)
  );

  reg deb_in;
  wire deb_out;

  debouncer deb(
    .i_clk(clk),
    .i_rst_n(rst_n),
    .i_in(deb_in),
    .o_out(deb_out)
  );

  reg [5:0] num;
  wire [3:0] ones;
  wire [3:0] tens;

  bcd bcd0(
    .i_in(num),
    .o_ones(ones),
    .o_tens(tens)
  );

  // monitoring for alu out
  always @(f) begin
    case (oc)
      3'b000: $display("[%0t] OC: ADD A: %d B: %d | F: %d", $time, a, b, f);
      3'b001: $display("[%0t] OC: SUB A: %d B: %d | F: %d", $time, a, b, f);
      3'b010: $display("[%0t] OC: MUL A: %d B: %d | F: %d", $time, a, b, f);
      3'b011: $display("[%0t] OC: DIV A: %d B: %d | F: %d", $time, a, b, f);
      3'b100: $display("[%0t] OC: NOT A: %b | F: %b", $time, a, f);
      3'b101: $display("[%0t] OC: XOR A: %b B: %b | F: %b", $time, a, b, f);
      3'b110: $display("[%0t] OC: OR A: %b B: %b | F: %b", $time, a, b, f);
      3'b111: $display("[%0t] OC: AND A: %b B: %b | F: %b", $time, a, b, f);
    endcase
  end

  // monitoring on register out
  always @(out) begin
    if (cl)
      $display("[%0t] OP: CLEAR | out: %b", $time, out);
    else if (ld)
      $display("[%0t] OP: LOAD value: %d | out: %b", $time, value, out);
    else if (inc)
      $display("[%0t] OP: INCREMENT | out: %b", $time, out);
    else if (dec)
      $display("[%0t] OP: DECREMENT | out: %b", $time, out);
    else if (sr)
      $display("[%0t] OP: SHIFT RIGHT ir: %b | out: %b", $time, insert, out);
    else if (sl)
      $display("[%0t] OP: SHIFT LEFT il: %b | out: %b", $time, insert, out);
  end

  always @(addr, mem_out) begin
    if (we)
      $display("[%0t] addr: %d write %d", $time, addr, data);
    else
      $display("[%0t] addr: %d read %d", $time, addr, mem_out);
  end

  always @(deb_out) begin
    $display("PROMENIO NA %b", deb_out);
  end

  integer i, ia, ib;

  initial begin
    // rst_n na pocetku
    rst_n = 0;
    repeat (2) @(posedge clk);
    rst_n = 1;
    // sistem je inicijalizovan

    $display("ALU");
    for (i = 0; i < 8; i = i + 1) begin
      for (ia = 0; ia < 5'b10000; ia = ia + 1) begin
        for (ib = 0; ib < 5'b10000; ib = ib + 1) begin
          oc <= i;
          a <= ia;
          b <= ib;
          #1;
        end
      end
    end
    $stop;

    $display("REGISTER");
    repeat (1000) begin
      i = $urandom_range(0,5);

      case (i)
        0: cl <= 1;
        1: ld <= 1;
        2: inc <= 1;
        3: dec <= 1;
        4: sr <= 1;
        5: sl <= 1;
      endcase

      value <= $random;
      insert <= $random;
      #20;

      {cl, ld, inc, dec, sr, sl} = 0;
    end
    $stop;

    #12;
    $display("MEM write");
    we = 1;
    for (i = 0; i < 64; i = i + 1) begin
      addr <= i;
      data <= $random;
      #20;
    end
    $stop;

    $display("MEM read");
    we = 0;
    repeat (20) begin
      addr <= $random;
      #20;
    end

    $finish;
  end

endmodule
