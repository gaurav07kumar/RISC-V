// =============================================================================
//  RISC-V Single-Cycle Top Module
//  Connects: IF → Decode (+ RegFile) → Execute → Memory → Write-Back
//
//  Supported instructions:
//    R-type : ADD, SUB, SLT, SLTU, XOR, OR, AND, SLL, SRL, SRA
//    Load   : LB, LH, LW, LBU, LHU
//    Store  : SB, SH, SW
//
//  BRAMs used:
//    blk_mem_gen_0 (32-bit wide) — Instruction Memory  (inside if_stage)
//    blk_mem_gen_0 (8-bit wide)  — Data Memory ×4       (inside data_mem_16kx8)
//
//  NOTE — Known issues in sub-modules (document / fix before synthesis):
//  1. decoder.v instantiates module "reg_file" but the file defines
//     "register_file". Rename the instantiation to "register_file".
//  2. decoder.v declares both an output port and an internal reg named "rd"
//     and "funct3" / "fmt_r" / "fmt_il" / "fmt_s". Remove the duplicate
//     internal reg declarations for these names.
//  3. decoder.v never drives d_mem_write_data. An always block
//     "if (fmt_s) d_mem_write_data = d_rs2;" must be added.
//  4. write_back_logic drives `write_ex_result_to_rd` / `write_d_mem_out_to_rd`
//     but those signals originate from the decoder — connect them correctly
//     (see top module instantiation below).
// =============================================================================

module riscv_top (
    input  wire        clk,          // system clock
    input  wire        reset,        // synchronous reset (active high)
    input  wire        fetch_enable  // enable instruction fetch + PC advance
);

// ---------------------------------------------------------------------------
// 1.  IF-Stage wires
// ---------------------------------------------------------------------------
wire [31:0] instruction;   // fetched instruction word
wire [31:0] pc_out;        // current PC value (registered, follows fetch)

// ---------------------------------------------------------------------------
// 2.  Decoder output wires
// ---------------------------------------------------------------------------
// — Data Arithmetic Unit inputs
wire [31:0] d_au_in1, d_au_in2;
wire        d_au_in1_type, d_au_in2_type;   // 0 = unsigned, 1 = signed
wire        d_au_op;                         // 0 = add, 1 = sub

// — Logic Unit inputs
wire [31:0] logic_unit_in1, logic_unit_in2;
wire [1:0]  logic_unit_op;

// — Shift Unit inputs
wire [31:0] shift_unit_in1;
wire [4:0]  shift_unit_in2;
wire [1:0]  shift_unit_op;

// — Address Arithmetic Unit inputs
wire [31:0] a_au_in1, a_au_in2;

// — Instruction format / control
wire        fmt_r, fmt_il, fmt_s;
wire [2:0]  funct3;

// — Data-memory control (driven by decoder)
wire [31:0] d_mem_write_data;   // data to store (rs2); see NOTE 3 above
wire        d_mem_en;
wire        d_mem_write_en;

// — Write-back selection (driven by decoder)
wire [4:0]  rd;
wire        write_ex_result_to_rd;    // 1 → write EX result to rd
wire        write_d_mem_out_to_rd;    // 1 → write mem load result to rd

// ---------------------------------------------------------------------------
// 3.  Execution-unit result wires
// ---------------------------------------------------------------------------
wire [31:0] data_arith_result;   // from arith_unit_data
wire        flag_lt;              // less-than flag from arith_unit_data
wire [31:0] address_arith_result;// from arith_unit_address
wire [31:0] logic_result;        // from logic_unit
wire [31:0] shift_result;        // from shift_unit

// ---------------------------------------------------------------------------
// 4.  Output-generator wires
// ---------------------------------------------------------------------------
wire [31:0] data_op_result;     // selected EX result for write-back / store
wire [31:0] data_mem_address;   // effective address for load/store

// ---------------------------------------------------------------------------
// 5.  Memory-stage wire
// ---------------------------------------------------------------------------
wire [31:0] d_mem_out;          // data read from data memory

// ---------------------------------------------------------------------------
// 6.  Write-back wires
// ---------------------------------------------------------------------------
wire [31:0] rd_write_data;      // data to write into rd
wire        reg_file_write_en;  // register-file write enable


// ===========================================================================
//  STAGE 1 — Instruction Fetch
//  if_stage internally contains:
//    • PC register (reg32)
//    • PC+4 adder (add4)
//    • Branch mux (mux32bit_2x1) — tied off; branch not yet supported
//    • Instruction BRAM (blk_mem_gen_0, 32-bit wide)
//    • Output PC register (reg32)
//
//  brDecision = 0  →  always select PC+4 (no branches yet)
//  brTarget   = 0  →  unused
//  clear      = reset  →  zeroes PC on reset
// ===========================================================================
if_stage IF_STAGE (
    .brDecision (1'b0),        // tie low — no branch support yet
    .brTarget   (32'd0),       // tie low
    .fetchEnable(fetch_enable),
    .clk        (clk),
    .clear      (reset),
    .ifOut      (instruction), // 32-bit instruction to decode stage
    .pcOut      (pc_out)       // PC snapshot (useful for debugging / JAL later)
);


// ===========================================================================
//  STAGE 2 — Decode + Register File
//  decoder_r_ld_st internally instantiates reg_file (the register file).
//  It reads rs1 / rs2 combinatorially and accepts write-back data from WB.
//
//  The decoder generates operands and control signals for every execution
//  unit (DAU, AAU, LU, SHU) and the data memory.
// ===========================================================================
decoder_r_ld_st DEC_STAGE (
    // ── Instruction input ──────────────────────────────────────────────────
    .inst                  (instruction),

    // ── Write-back feedback (from WB stage, closes the loop) ───────────────
    .rd_write_data_from_wb (rd_write_data),
    .rd_write_en_from_wb   (reg_file_write_en),
    .clock                 (clk),

    // ── Data Arithmetic Unit operands & control ────────────────────────────
    .d_au_in1      (d_au_in1),
    .d_au_in2      (d_au_in2),
    .d_au_in1_type (d_au_in1_type),
    .d_au_in2_type (d_au_in2_type),
    .d_au_op       (d_au_op),

    // ── Logic Unit operands & control ─────────────────────────────────────
    .logic_unit_in1(logic_unit_in1),
    .logic_unit_in2(logic_unit_in2),
    .logic_unit_op (logic_unit_op),

    // ── Shift Unit operands & control ─────────────────────────────────────
    .shift_unit_in1(shift_unit_in1),
    .shift_unit_in2(shift_unit_in2),
    .shift_unit_op (shift_unit_op),

    // ── Address Arithmetic Unit operands ──────────────────────────────────
    .a_au_in1      (a_au_in1),
    .a_au_in2      (a_au_in2),

    // ── Instruction-format flags & funct3 ─────────────────────────────────
    .fmt_r         (fmt_r),
    .fmt_il        (fmt_il),
    .fmt_s         (fmt_s),
    .funct3        (funct3),

    // ── Data-memory control ───────────────────────────────────────────────
    .d_mem_write_data(d_mem_write_data), // rs2 value for store (fix NOTE 3)
    .d_mem_en        (d_mem_en),
    .d_mem_write_en  (d_mem_write_en),

    // ── Destination register & write-back selects ─────────────────────────
    .rd                    (rd),
    .write_ex_result_to_rd (write_ex_result_to_rd),
    .write_d_mem_out_to_rd (write_d_mem_out_to_rd)
);


// ===========================================================================
//  STAGE 3 — Execute
//  Four parallel functional units; out_gen picks the right one.
// ===========================================================================

// 3a. Data Arithmetic Unit  (ADD / SUB / SLT / SLTU)
arith_unit_data DAU (
    .operand_1          (d_au_in1),
    .operand_2          (d_au_in2),
    .operand_1_type     (d_au_in1_type),
    .operand_2_type     (d_au_in2_type),
    .operation          (d_au_op),
    .result_of_operation(data_arith_result),
    .flag_lt            (flag_lt)
);

// 3b. Address Arithmetic Unit  (Load / Store effective address: rs1 + imm)
arith_unit_address AAU (
    .operand_1          (a_au_in1),
    .operand_2          (a_au_in2),
    .address_arith_result(address_arith_result)
);

// 3c. Logic Unit  (XOR / OR / AND)
logic_unit LU (
    .operand_1          (logic_unit_in1),
    .operand_2          (logic_unit_in2),
    .operation          (logic_unit_op),
    .result_of_operation(logic_result)
);

// 3d. Shift Unit  (SLL / SRL / SRA)
shift_unit SHU (
    .operand_1          (shift_unit_in1),
    .operand_2          (shift_unit_in2),
    .operation          (shift_unit_op),
    .result_of_operation(shift_result)
);

// 3e. Output Generator — selects data_op_result and data_mem_address
//     data_op_result   → goes to Write-Back (R-type result)
//     data_mem_address → goes to Data Memory (load/store EA)
out_gen OG (
    // outputs
    .data_op_result      (data_op_result),
    .data_mem_address    (data_mem_address),
    // instruction-type inputs
    .is_fmt_r            (fmt_r),
    .is_fmt_il           (fmt_il),
    .is_fmt_s            (fmt_s),
    .i_funct3            (funct3),
    // functional-unit results
    .data_arith_result   (data_arith_result),
    .logic_result        (logic_result),
    .shift_result        (shift_result),
    .flag_lt             (flag_lt),
    .address_arith_result(address_arith_result)
);


// ===========================================================================
//  STAGE 4 — Memory Access
//  data_mem_16kx8 wraps four 4kx8 BRAM instances (blk_mem_gen_0).
//
//  Address mapping:
//    d_mem_address[13:2]  → word-aligned 12-bit BRAM address
//    d_mem_address[1:0]   → byte-select within word
//
//  d_mem_rw_size is driven by funct3[1:0]:
//    2'b00 = byte   (LB/LBU/SB)
//    2'b01 = half   (LH/LHU/SH)
//    2'b10 = word   (LW/SW)
// ===========================================================================
data_mem_16kx8 DMEM (
    .d_mem_address  (data_mem_address[13:0]),  // 14-bit byte address
    .d_mem_data_in  (d_mem_write_data),         // data from rs2 (stores)
    .d_mem_en       (d_mem_en),
    .d_mem_write_en (d_mem_write_en),
    .d_mem_clock    (clk),
    .d_mem_rw_size  (funct3[1:0]),              // 00=byte 01=half 10=word
    .d_mem_out      (d_mem_out)                 // 32-bit read data
);


// ===========================================================================
//  STAGE 5 — Write-Back
//  Selects between:
//    • data_op_result  (R-type instruction result)
//    • d_mem_out       (load instruction data, sign/zero-extended per funct3)
//
//  The selected value and write-enable are fed back into the decoder so the
//  register file can be updated at the NEXT positive clock edge.
//
//  write_back_logic also uses:
//    • funct3_val           → determines sign/zero extension for loads
//    • d_mem_address_2lsbs  → selects correct byte/half within the 32-bit
//                             BRAM word for sub-word loads
// ===========================================================================
write_back_logic WB (
    .ex_unit_result       (data_op_result),
    .data_mem_output      (d_mem_out),
    .ex_unit_result_write (write_ex_result_to_rd),
    .data_mem_output_write(write_d_mem_out_to_rd),
    .funct3_val           (funct3),
    .d_mem_address_2lsbs  (data_mem_address[1:0]),
    // outputs → feed back to decoder / register file
    .rd_write_data        (rd_write_data),
    .reg_file_write_en    (reg_file_write_en)
);

endmodule