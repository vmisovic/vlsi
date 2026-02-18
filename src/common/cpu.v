module cpu #(
  parameter ADDR_WIDTH = 6,
  parameter DATA_WIDTH = 16
)(
  input i_clk,
  input i_rst_n,

  output [ADDR_WIDTH-1:0] o_addr,
  output [DATA_WIDTH-1:0] o_data,
  output o_we,
  input [DATA_WIDTH-1:0] i_mem,

  input [DATA_WIDTH-1:0] i_in,
  input i_control,
  output o_status,

  output [DATA_WIDTH-1:0] o_out,

  output [ADDR_WIDTH-1:0] o_pc,
  output [ADDR_WIDTH-1:0] o_sp
);
  // Control signals
  reg pc_ld = 0, pc_inc = 0, pc_dec = 0;
  reg [ADDR_WIDTH-1:0] pc_value = 0;
  wire [ADDR_WIDTH-1:0] pc_out;

  reg sp_ld = 0, sp_inc = 0, sp_dec = 0;
  reg [ADDR_WIDTH-1:0] sp_value = 0;
  wire [ADDR_WIDTH-1:0] sp_out;

  reg ir_ld = 0;
  reg [2*DATA_WIDTH-1:0] ir_value = 0;
  wire [2*DATA_WIDTH-1:0] ir_out;

  reg mar_ld = 0, mar_inc = 0, mar_dec = 0;
  reg [ADDR_WIDTH-1:0] mar_value = 0;
  wire [ADDR_WIDTH-1:0] mar_out;

  reg mdr_ld = 0;
  reg [DATA_WIDTH-1:0] mdr_value = 0;
  wire [DATA_WIDTH-1:0] mdr_out;

  reg acc_ld = 0, acc_inc = 0, acc_dec = 0;
  reg acc_sr = 0, acc_insert = 0, acc_sl = 0, acc_il = 0;
  reg [DATA_WIDTH-1:0] acc_value = 0;
  wire [DATA_WIDTH-1:0] acc_out;

  // Register instantiations
  register #(
    .DATA_WIDTH(ADDR_WIDTH),
    .INIT_VALUE(8)
  ) pc(
    .i_clk(~i_clk),
    .i_rst_n(i_rst_n),
    .i_cl(1'b0),
    .i_ld(pc_ld),
    .i_in(pc_value),
    .i_inc(pc_inc),
    .i_dec(pc_dec),
    .i_sr(1'b0),
    .i_ir(1'b0),
    .i_sl(1'b0),
    .i_il(1'b0),
    .o_out(pc_out)
  );

  register #(
    .DATA_WIDTH(ADDR_WIDTH)
  ) sp(
    .i_clk(~i_clk),
    .i_rst_n(i_rst_n),
    .i_cl(1'b0),
    .i_ld(sp_ld),
    .i_in(sp_value),
    .i_inc(sp_inc),
    .i_dec(sp_dec),
    .i_sr(1'b0),
    .i_ir(1'b0),
    .i_sl(1'b0),
    .i_il(1'b0),
    .o_out(sp_out)
  );

  register #(
    .DATA_WIDTH(2 * DATA_WIDTH)
  ) ir(
    .i_clk(~i_clk),
    .i_rst_n(i_rst_n),
    .i_cl(1'b0),
    .i_ld(ir_ld),
    .i_in(ir_value),
    .i_inc(1'b0),
    .i_dec(1'b0),
    .i_sr(1'b0),
    .i_ir(1'b0),
    .i_sl(1'b0),
    .i_il(1'b0),
    .o_out(ir_out)
  );

  register #(
    .DATA_WIDTH(ADDR_WIDTH)
  ) mar(
    .i_clk(~i_clk),
    .i_rst_n(i_rst_n),
    .i_cl(1'b0),
    .i_ld(mar_ld),
    .i_in(mar_value),
    .i_inc(mar_inc),
    .i_dec(mar_dec),
    .i_sr(1'b0),
    .i_ir(1'b0),
    .i_sl(1'b0),
    .i_il(1'b0),
    .o_out(mar_out)
  );

  register #(
    .DATA_WIDTH(DATA_WIDTH)
  ) mdr(
    .i_clk(~i_clk),
    .i_rst_n(i_rst_n),
    .i_cl(1'b0),
    .i_ld(mdr_ld),
    .i_in(mdr_value),
    .i_inc(1'b0),
    .i_dec(1'b0),
    .i_sr(1'b0),
    .i_ir(1'b0),
    .i_sl(1'b0),
    .i_il(1'b0),
    .o_out(mdr_out)
  );

  register #(
    .DATA_WIDTH(DATA_WIDTH)
  ) acc(
    .i_clk(~i_clk),
    .i_rst_n(i_rst_n),
    .i_cl(1'b0),
    .i_ld(acc_ld),
    .i_in(acc_value),
    .i_inc(acc_inc),
    .i_dec(acc_dec),
    .i_sr(acc_sr),
    .i_ir(acc_insert),
    .i_sl(acc_sl),
    .i_il(acc_il),
    .o_out(acc_out)
  );

  // Write enable signal
  reg r_we = 0;
  assign o_we = r_we;

  // Instruction decode
  wire [3:0] opcode = ir_out[2*DATA_WIDTH-1:2*DATA_WIDTH-4];  // [31:28]

  // Destination (X)
  wire op3_indirect = ir_out[2*DATA_WIDTH-5];                 // [27]
  wire [2:0] op3_addr = ir_out[2*DATA_WIDTH-6:2*DATA_WIDTH-8]; // [26:24]

  // Operand 1 (Y)
  wire op1_indirect = ir_out[2*DATA_WIDTH-9];                 // [23]
  wire [2:0] op1_addr = ir_out[2*DATA_WIDTH-10:2*DATA_WIDTH-12]; // [22:20]

  // Operand 2 (Z)
  wire op2_indirect = ir_out[2*DATA_WIDTH-13];                // [19]
  wire [2:0] op2_addr = ir_out[2*DATA_WIDTH-14:2*DATA_WIDTH-16]; // [18:16]

  // Immediate value (second word)
  wire [DATA_WIDTH-1:0] immediate = ir_out[DATA_WIDTH-1:0];   // [15:0]

  // Temporary registers for operands
  reg [2:0] alu_operation = 0;
  reg [DATA_WIDTH-1:0] alu_operandA = 0;
  reg [DATA_WIDTH-1:0] alu_operandB = 0;
  wire [DATA_WIDTH-1:0] alu_out;
  reg [DATA_WIDTH-1:0] r_out = 0;

  // scan code status signal
  reg r_status = 0;
  assign o_status = r_status;

  // ALU
  alu #(
    .DATA_WIDTH(DATA_WIDTH)
  ) alu0(
    .i_oc(alu_operation),
    .i_a(alu_operandA),
    .i_b(alu_operandB),
    .o_f(alu_out)
  );

  // Output assignments
  assign o_out = r_out;
  assign o_addr = mar_out;
  assign o_data = mdr_out;
  assign o_pc = pc_out;
  assign o_sp = sp_out;

  // State definitions
  // Instruction Fetch
  localparam FETCH           = 'd0;
  localparam FETCH_WAIT      = 'd1;
  localparam FETCH_LOAD      = 'd2;

  // Decode (and imm mar set)
  localparam DECODE          = 'd3;

  // Immediate fetch (second word)
  localparam FETCH_IMM_WAIT  = 'd4;
  localparam FETCH_IMM_LOAD  = 'd5;

  // Operand 1
  localparam OP1_ADDR        = 'd6;
  localparam OP1_WAIT        = 'd7;
  localparam OP1_LOAD        = 'd8;
  localparam OP1_IND_WAIT    = 'd9;
  localparam OP1_IND_LOAD    = 'd10;

  // Operand 2
  localparam OP2_ADDR        = 'd11;
  localparam OP2_WAIT        = 'd12;
  localparam OP2_LOAD        = 'd13;
  localparam OP2_IND_WAIT    = 'd14;
  localparam OP2_IND_LOAD    = 'd15;

  // Operand 3
  localparam OP3_ADDR        = 'd16;
  localparam OP3_WAIT        = 'd17;
  localparam OP3_LOAD        = 'd18;
  localparam OP3_IND_WAIT    = 'd19;
  localparam OP3_IND_LOAD    = 'd20;

  localparam INPUT_WAIT      = 'd21;

  // Execute & Writeback
  localparam EXECUTE         = 'd22;
  localparam DEST_ADDR       = 'd23;
  localparam DEST_INDIRECT   = 'd24;
  localparam DEST_WAIT       = 'd25;
  localparam WRITE_BACK      = 'd26;

  localparam STACK_IND_ADDR  = 'd27;
  localparam STACK_IND_WAIT  = 'd28;
  localparam STACK_IND_LOAD  = 'd29;

  localparam NEXT            = 'd30;
  localparam END             = 'd31;

  reg [6:0] r_state = FETCH;

  // Helper function to check if instruction needs immediate value
  function needs_immediate;
    input [3:0] op;
    begin
      case (op)
        4'b1100, // JMP
        4'b1001: // BEQ
          needs_immediate = 1;
        default:
          needs_immediate = 0;
      endcase
    end
  endfunction

  // used in exec
  wire w_should_jump =
    (opcode == 4'b1100) || // JMP
    (opcode == 4'b1001 && alu_operandA == alu_operandB); // BEQ

  //always @(o_we, o_addr, o_data, i_mem) begin
  //  if (o_we)
  //    $display("[%0t] MEM WR: addr: %d data: %d", $time, o_addr, o_data);
  //  else
  //    $display("[%0t] MEM RE: addr: %d data: %d", $time, o_addr, i_mem);
  //end

  // Main state machine
  always @(posedge i_clk or negedge i_rst_n) begin
    if (!i_rst_n) begin
      r_state <= FETCH;
      alu_operandA <= 0;
      alu_operandB <= 0;
      alu_operation <= 0;
      r_we <= 0;
    end else begin
      // Default values for control signals (overridden by states as needed)
      pc_ld <= 0; pc_inc <= 0; pc_dec <= 0; pc_value <= 0;
      sp_ld <= 0; sp_inc <= 0; sp_dec <= 0; sp_value <= 0;
      ir_ld <= 0; ir_value <= 0;
      mar_ld <= 0; mar_inc <= 0; mar_dec <= 0; mar_value <= 0;
      mdr_ld <= 0; mdr_value <= 0;
      acc_ld <= 0; acc_inc <= 0; acc_dec <= 0; acc_value <= 0;
      acc_sr <= 0; acc_insert <= 0; acc_sl <= 0; acc_il <= 0;
      r_we <= 0;  // Default: READ mode

      case (r_state)
        // ===== INSTRUCTION FETCH =====
        FETCH: begin
          // clear alu inputs
          alu_operandA <= 0;
          alu_operandB <= 0;
          alu_operation <= 0;
          $display("FETCH");
          // MAR ← PC (postavi adresu)
          mar_ld <= 1;
          mar_value <= pc_out;
          r_state <= FETCH_WAIT;
        end

        FETCH_WAIT: begin
          $display("FETCH_WAIT");
          // MDR ← Memory[MAR]
          mdr_ld <= 1;
          mdr_value <= i_mem;
          r_state <= FETCH_LOAD;
        end

        FETCH_LOAD: begin
          $display("FETCH_LOAD");
          // IR[31:16] ← MDR
          $display("mdr_out %b", mdr_out);
          ir_ld <= 1;
          ir_value <= {mdr_out, 16'h0000};

          // PC ← PC + 1
          pc_inc <= 1;
          r_state <= DECODE;
        end

        // ===== DECODE =====
        DECODE: begin
          $display("DECODE");
          $display("ir_out %b", ir_out);
          // Sada je ir_out validan, opcode wire je dostupan
          if (needs_immediate(opcode)) begin
            // MAR ← PC (adresa za immediate vrednost)
            mar_ld <= 1;
            mar_value <= pc_out;
            r_state <= FETCH_IMM_WAIT;
          end else
            r_state <= OP1_ADDR;

          // different logic branching
          $display("opcode %b", opcode);
          case (opcode)
            4'b0111: r_state <= INPUT_WAIT; // IN
            4'b1000: r_state <= OP3_ADDR; // OUT
            4'b0101: r_state <= OP3_ADDR; // PUSH
            4'b0110: begin // POP
              // prepare sp for reading memory
              sp_dec <= 1;
              r_state <= STACK_IND_ADDR;
            end
            4'b1100: r_state <= EXECUTE; // JMP
            4'b1111: begin // STOP
              // if X Y or Z is set print all
              if ({ir_out[2*DATA_WIDTH-5:DATA_WIDTH]})
                r_state <= OP3_ADDR;
              else
                r_state <= END;
            end
            default: ;
          endcase
        end

        // ===== IMMEDIATE FETCH =====
        FETCH_IMM_WAIT: begin
          $display("FETCH_IMM_WAIT");
          // MDR ← Memory[MAR]
          mdr_ld <= 1;
          mdr_value <= i_mem;

          // PC ← PC + 1
          pc_inc <= 1;
          r_state <= FETCH_IMM_LOAD;
        end

        FETCH_IMM_LOAD: begin
          $display("FETCH_IMM_LOAD");
          // IR[15:0] ← MDR (upisi niži deo)
          ir_ld <= 1;
          ir_value <= {ir_out[31:16], mdr_out};
          r_state <= OP1_ADDR;
        end

        // ===== OPERAND 1 =====
        OP1_ADDR: begin
          $display("OP1_ADDR");
          $display("op1_addr %d", op1_addr);
          // MAR ← op1_addr[2:0] (adresa registra 0-7)
          mar_ld <= 1;
          mar_value <= {{(ADDR_WIDTH-3){1'b0}}, op1_addr};
          r_state <= OP1_WAIT;
        end

        OP1_WAIT: begin
          $display("OP1_WAIT");
          // MDR ← Memory[MAR] (sada je i_mem validan)
          mdr_ld <= 1;
          mdr_value <= i_mem;
          $display("i_mem %d", i_mem);
          r_state <= OP1_LOAD;
        end

        OP1_LOAD: begin
          $display("OP1_LOAD");
          $display("mdr_out %d", mdr_out);
          $display("op1_indirect %d", op1_indirect);

          if (op1_indirect) begin
            $display("OP1_LOAD usao u if");
            // MAR ← MDR (indirektna adresa iz registra)
            mar_ld <= 1;
            mar_value <= mdr_out[ADDR_WIDTH-1:0];
            r_state <= OP1_IND_WAIT;
          end else begin
            // A ← MDR (sada je mdr_out validan)
            alu_operandA <= mdr_out;
            r_state <= OP2_ADDR;
          end
        end

        OP1_IND_WAIT: begin
          $display("OP1_IND_WAIT");
          // MDR ← Memory[MAR] (sada je i_mem validan)
          mdr_ld <= 1;
          mdr_value <= i_mem;
          r_state <= OP1_IND_LOAD;
        end

        OP1_IND_LOAD: begin
          $display("OP1_IND_LOAD");
          // A ← MDR
          alu_operandA <= mdr_out;
          r_state <= OP2_ADDR;
        end

        // ===== OPERAND 2 =====
        OP2_ADDR: begin
          $display("OP2_ADDR");
          $display("op2_addr %d", op2_addr);
          // MAR ← op2_addr[2:0] (adresa registra 0-7)
          mar_ld <= 1;
          mar_value <= {{(ADDR_WIDTH-3){1'b0}}, op2_addr};
          r_state <= OP2_WAIT;

          // different logic branching
          case (opcode)
            4'b0000: begin // MOV
              if ({op2_indirect, op2_addr} == 4'b0000) begin
                alu_operandB <= 0;
                r_state <= EXECUTE;
              end else // ERROR
                r_state <= END;
            end
            default: ;
          endcase
        end

        OP2_WAIT: begin
          $display("OP2_WAIT");
          // MDR ← Memory[MAR] (sada je i_mem validan)
          mdr_ld <= 1;
          mdr_value <= i_mem;
          $display("i_mem %d", i_mem);
          r_state <= OP2_LOAD;
        end

        OP2_LOAD: begin
          $display("OP2_LOAD");
          $display("mdr_out %d", mdr_out);

          if (op2_indirect) begin
            // MAR ← MDR (indirektna adresa iz registra)
            mar_ld <= 1;
            mar_value <= mdr_out[ADDR_WIDTH-1:0];
            r_state <= OP2_IND_WAIT;
          end else begin
            // B ← MDR (sada je mdr_out validan)
            alu_operandB <= mdr_out;
            r_state <= EXECUTE;
          end
        end

        OP2_IND_WAIT: begin
          $display("OP2_IND_WAIT");
          // MDR ← Memory[MAR] (sada je i_mem validan)
          mdr_ld <= 1;
          mdr_value <= i_mem;
          r_state <= OP2_IND_LOAD;
        end

        OP2_IND_LOAD: begin
          $display("OP2_IND_LOAD");
          // B ← MDR
          alu_operandB <= mdr_out;
          r_state <= EXECUTE;
        end

        // ===== OPERAND 3 =====
        OP3_ADDR: begin
          $display("OP3_ADDR");
          $display("op3_addr %d", op3_addr);
          // MAR ← op3_addr[2:0] (adresa registra 0-7)
          mar_ld <= 1;
          mar_value <= {{(ADDR_WIDTH-3){1'b0}}, op3_addr};
          r_state <= OP3_WAIT;
        end

        OP3_WAIT: begin
          $display("OP3_WAIT");
          // MDR ← Memory[MAR] (sada je i_mem validan)
          mdr_ld <= 1;
          mdr_value <= i_mem;
          $display("i_mem %d", i_mem);
          r_state <= OP3_LOAD;
        end

        OP3_LOAD: begin
          $display("OP3_LOAD");
          $display("mdr_out %d", mdr_out);

          if (op3_indirect) begin
            // MAR ← MDR (indirektna adresa iz registra)
            mar_ld <= 1;
            mar_value <= mdr_out[ADDR_WIDTH-1:0];
            r_state <= OP3_IND_WAIT;
          end else begin
            // A ← MDR (sada je mdr_out validan)
            alu_operandA <= mdr_out;
            alu_operandB <= 0;
            r_state <= EXECUTE;
          end
        end

        OP3_IND_WAIT: begin
          $display("OP3_IND_WAIT");
          // MDR ← Memory[MAR] (sada je i_mem validan)
          mdr_ld <= 1;
          mdr_value <= i_mem;
          r_state <= OP3_IND_LOAD;
        end

        OP3_IND_LOAD: begin
          $display("OP3_IND_LOAD");
          // A ← MDR
          alu_operandA <= mdr_out;
          r_state <= EXECUTE;
        end

        // ===== STACK_IND =====
        STACK_IND_ADDR: begin
          $display("STACK_IND_ADDR");
          // MAR ← op3_addr[2:0] (adresa registra 0-7)
          mar_ld <= 1;
          mar_value <= sp_out;
          r_state <= STACK_IND_WAIT;
        end

        STACK_IND_WAIT: begin
          $display("STACK_IND_WAIT");
          // MDR ← Memory[MAR] (sada je i_mem validan)
          mdr_ld <= 1;
          mdr_value <= i_mem;
          $display("i_mem %d", i_mem);
          r_state <= STACK_IND_LOAD;
        end

        STACK_IND_LOAD: begin
          $display("STACK_IND_LOAD");
          $display("mdr_out %d", mdr_out);

          // A ← MDR (sada je mdr_out validan)
          alu_operandA <= mdr_out;
          alu_operandB <= 0;
          r_state <= EXECUTE;
        end

        // ===== IN =====
        INPUT_WAIT: begin
          $display("INPUT_WAIT");
          // A ← in
          r_status <= 1'b1;
          // if scan_codes module sets control
          if (i_control == 1'b1) begin
            alu_operandA <= i_in;
            r_state <= EXECUTE;
            r_status <= 1'b0;
          end
        end

        // ===== EXECUTE =====
        EXECUTE: begin
          $display("EXECUTE");
          $display("alu_operandA %d", alu_operandA);
          $display("alu_operandB %d", alu_operandB);
          // ALU operacija: alu_out ← alu_operandA op alu_operandB
          alu_operation <= 3'b000; // default alu operation is ADD
          // MOV IN OUT set A
          case (opcode)
            4'b0000: ; // MOV
            4'b0001: alu_operation <= 3'b000; // ADD
            4'b0010: alu_operation <= 3'b001; // SUB
            4'b0011: alu_operation <= 3'b010; // MUL
            4'b0100: alu_operation <= 3'b011; // DIV
            4'b0101: ; // PUSH
            4'b0110: ; // POP
            4'b0111: ; // IN
            4'b1000: r_out <= alu_operandA; // OUT
            4'b1111: r_state <= END; // STOP
            default: r_state <= END;
          endcase
          r_state <= DEST_ADDR;

          if (w_should_jump) begin
            $display("jump in progress");
            $display("new pc is %d", immediate);
            pc_ld <= 1;
            pc_value <= immediate;
            r_state <= FETCH;
          end
          // alu_out ce biti setovano u sledecem taktu
        end

        // ===== WRITE BACK =====
        DEST_ADDR: begin
          $display("DEST_ADDR");
          // MAR ← op3_addr[2:0] (adresa odredišnog registra 0-7)
          mar_ld <= 1;
          if (opcode == 4'b0101) begin // PUSH
            mar_value <= sp_out;
            sp_dec <= 1;
          end else
            mar_value <= {{(ADDR_WIDTH-3){1'b0}}, op3_addr};

          // pripremi result u MDR za upis
          mdr_ld <= 1;
          mdr_value <= alu_out;

          if (op3_indirect)
            r_state <= DEST_INDIRECT;  // Prvo pročitaj indirektnu adresu
          else begin
            r_state <= WRITE_BACK;
          end
        end

        DEST_INDIRECT: begin
          $display("DEST_INDIRECT");
          // MDR ← Memory[MAR] (pročitaj indirektnu adresu iz registra)
          mdr_ld <= 1;
          mdr_value <= i_mem;
          r_state <= DEST_WAIT;
        end

        DEST_WAIT: begin
          $display("DEST_WAIT");
          // MAR ← MDR (indirektna adresa)
          mar_ld <= 1;
          mar_value <= mdr_out[ADDR_WIDTH-1:0];

         r_state <= WRITE_BACK;
        end

        WRITE_BACK: begin
          $display("WRITE_BACK");
          // Memory[MAR] ← MDR (aktiviraj write enable)
          r_we <= 1;
          r_state <= NEXT;
        end

        NEXT: begin
          $display("NEXT");
          r_we <= 0;
          r_state <= FETCH;
        end

        END: r_state <= END;
        default: r_state <= FETCH;
      endcase
    end
  end

endmodule
