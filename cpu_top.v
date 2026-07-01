// ============================================================
// cpu_top.v -- Top-level 4-bit single-cycle CPU
// ============================================================
// Wires together: Program Counter, Instruction Memory,
// Control Unit, Register File, ALU, and Data Memory.
// ============================================================
module cpu_top(
    input        clk,
    input        rst,
    output       halted,          // 1 once HALT has been fetched & executed
    output [3:0] pc_out,          // for waveform / debug visibility
    output [11:0] instr_out,
    output [3:0] alu_result_out,
    output [3:0] r0_out, r1_out, r2_out, r3_out
);

    // ---------------- Program Counter ----------------
    reg [3:0] pc;
    assign pc_out = pc;

    // ---------------- Instruction Fetch ----------------
    wire [11:0] instr;
    imem IMEM (
        .pc(pc),
        .instr(instr)
    );
    assign instr_out = instr;

    // ---------------- Instruction Decode fields ----------------
    wire [3:0] opcode = instr[11:8];
    wire [1:0] rd_addr = instr[7:6];
    wire [1:0] rs_addr = instr[5:4];
    wire [3:0] imm     = instr[3:0];

    // ---------------- Control Unit ----------------
    wire        reg_write, mem_read, mem_write, pc_jump, pc_jz, halt;
    wire [2:0]  alu_op;
    wire [1:0]  write_src;
    wire        zero_flag;

    control_unit CU (
        .opcode(opcode),
        .zero_flag(zero_flag),
        .reg_write(reg_write),
        .alu_op(alu_op),
        .write_src(write_src),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .pc_jump(pc_jump),
        .pc_jz(pc_jz),
        .halt(halt)
    );

    // ---------------- Register File ----------------
    wire [3:0] rd_data, rs_data;
    wire [3:0] wr_data;

    regfile4 RF (
        .clk(clk),
        .rst(rst),
        .we_en(reg_write),
        .rd_addr(rd_addr),
        .rs_addr(rs_addr),
        .wr_data(wr_data),
        .rd_data(rd_data),
        .rs_data(rs_data)
    );

    assign r0_out = RF.regs[0];
    assign r1_out = RF.regs[1];
    assign r2_out = RF.regs[2];
    assign r3_out = RF.regs[3];

    // ---------------- ALU ----------------
    // Operand A is always Rd's current value; operand B is
    // either Rs's value or the immediate, chosen per alu_op
    // (ALU_PASS / LDI routes "imm" straight through as B).
    wire [3:0] alu_b = (opcode == 4'b0001) ? imm : rs_data; // LDI uses immediate
    wire [3:0] alu_result;

    alu4 ALU (
        .a(rd_data),
        .b(alu_b),
        .alu_op(alu_op),
        .result(alu_result),
        .zero(zero_flag)
    );
    assign alu_result_out = alu_result;

    // ---------------- Data Memory ----------------
    // LOAD  Rd, [Rs]  -> address = Rs (rs_data), destination = Rd
    // STORE Rs, [Rd]  -> address = Rd (rd_data), data source  = Rs (rs_data)
    wire [3:0] mem_addr = (opcode == 4'b1001) ? rd_data : rs_data; // 1001 = STORE
    wire [3:0] mem_rd_data;

    dmem DMEM (
        .clk(clk),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .addr(mem_addr),
        .wr_data(rs_data),        // value stored on STORE
        .rd_data(mem_rd_data)
    );

    // ---------------- Write-back mux ----------------
    assign wr_data = (write_src == 2'b01) ? imm :
                      (write_src == 2'b10) ? mem_rd_data :
                      alu_result;

    // ---------------- Next PC logic ----------------
    // Freeze the PC the very instant HALT is decoded (combinational
    // "halt" signal), not one cycle later -- otherwise the CPU would
    // fetch and execute one extra (wrong) instruction past HALT.
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc <= 4'b0000;
        end else if (!halt && !halted_reg) begin
            if (pc_jump)
                pc <= imm;
            else if (pc_jz && zero_flag)
                pc <= imm;
            else
                pc <= pc + 4'b0001;
        end
    end

    // Latch halted state once HALT is decoded (visible to the testbench
    // one cycle after "halt" itself, which is fine since PC is already frozen)
    reg halted_reg;
    always @(posedge clk or posedge rst) begin
        if (rst)
            halted_reg <= 1'b0;
        else if (halt)
            halted_reg <= 1'b1;
    end
    assign halted = halted_reg;

endmodule
