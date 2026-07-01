// ============================================================
// control_unit.v -- Decodes the 4-bit opcode into control signals
// ============================================================
// Opcode map (instruction bits [11:8]):
//   0000  NOP
//   0001  LDI   Rd, imm      Rd <= imm
//   0010  ADD   Rd, Rs       Rd <= Rd + Rs
//   0011  SUB   Rd, Rs       Rd <= Rd - Rs
//   0100  AND   Rd, Rs       Rd <= Rd & Rs
//   0101  OR    Rd, Rs       Rd <= Rd | Rs
//   0110  XOR   Rd, Rs       Rd <= Rd ^ Rs
//   0111  NOT   Rd           Rd <= ~Rd
//   1000  LOAD  Rd, [Rs]     Rd <= Mem[Rs]
//   1001  STORE Rs, [Rd]     Mem[Rd] <= Rs   (Rd field = address reg)
//   1010  JMP   imm          PC <= imm
//   1011  JZ    Rd, imm      if (Rd == 0) PC <= imm
//   1111  HALT                stop execution
// ============================================================
module control_unit(
    input  [3:0] opcode,
    input        zero_flag,     // 1 if ALU result / tested register == 0

    output reg        reg_write,   // enable register file write
    output reg [2:0]  alu_op,      // ALU operation select
    output reg [1:0]  write_src,   // 00 = ALU result, 01 = imm, 10 = mem data
    output reg         mem_read,   // enable data memory read
    output reg         mem_write,  // enable data memory write
    output reg         pc_jump,    // unconditional jump
    output reg         pc_jz,      // jump only if zero_flag
    output reg         halt        // stop the processor
);

    // ALU op encodings (must match alu4.v)
    localparam ALU_ADD  = 3'b000;
    localparam ALU_SUB  = 3'b001;
    localparam ALU_AND  = 3'b010;
    localparam ALU_OR   = 3'b011;
    localparam ALU_XOR  = 3'b100;
    localparam ALU_NOT  = 3'b101;
    localparam ALU_PASS = 3'b110;

    // Opcodes
    localparam OP_NOP   = 4'b0000;
    localparam OP_LDI   = 4'b0001;
    localparam OP_ADD   = 4'b0010;
    localparam OP_SUB   = 4'b0011;
    localparam OP_AND   = 4'b0100;
    localparam OP_OR    = 4'b0101;
    localparam OP_XOR   = 4'b0110;
    localparam OP_NOT   = 4'b0111;
    localparam OP_LOAD  = 4'b1000;
    localparam OP_STORE = 4'b1001;
    localparam OP_JMP   = 4'b1010;
    localparam OP_JZ    = 4'b1011;
    localparam OP_HALT  = 4'b1111;

    always @(*) begin
        // Safe defaults every cycle
        reg_write = 1'b0;
        alu_op    = ALU_ADD;
        write_src = 2'b00;
        mem_read  = 1'b0;
        mem_write = 1'b0;
        pc_jump   = 1'b0;
        pc_jz     = 1'b0;
        halt      = 1'b0;

        case (opcode)
            OP_NOP: begin
                // do nothing
            end

            OP_LDI: begin
                reg_write = 1'b1;
                alu_op    = ALU_PASS;
                write_src = 2'b01;   // write immediate
            end

            OP_ADD: begin
                reg_write = 1'b1;
                alu_op    = ALU_ADD;
                write_src = 2'b00;
            end

            OP_SUB: begin
                reg_write = 1'b1;
                alu_op    = ALU_SUB;
                write_src = 2'b00;
            end

            OP_AND: begin
                reg_write = 1'b1;
                alu_op    = ALU_AND;
                write_src = 2'b00;
            end

            OP_OR: begin
                reg_write = 1'b1;
                alu_op    = ALU_OR;
                write_src = 2'b00;
            end

            OP_XOR: begin
                reg_write = 1'b1;
                alu_op    = ALU_XOR;
                write_src = 2'b00;
            end

            OP_NOT: begin
                reg_write = 1'b1;
                alu_op    = ALU_NOT;
                write_src = 2'b00;
            end

            OP_LOAD: begin
                reg_write = 1'b1;
                mem_read  = 1'b1;
                write_src = 2'b10;   // write memory data
            end

            OP_STORE: begin
                mem_write = 1'b1;
            end

            OP_JMP: begin
                pc_jump = 1'b1;
            end

            OP_JZ: begin
                pc_jz = 1'b1;
            end

            OP_HALT: begin
                halt = 1'b1;
            end

            default: begin
                // treat unknown opcodes as NOP
            end
        endcase
    end

endmodule
