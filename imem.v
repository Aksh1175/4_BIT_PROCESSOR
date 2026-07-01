// ============================================================
// imem.v -- Instruction Memory: 16 locations x 12-bit instruction
// ============================================================
// Instruction format (12 bits):
//   [11:8] opcode   [7:6] Rd   [5:4] Rs   [3:0] imm
//
// Demo program (see README.md for full trace):
//   0:  LDI  R0, 5
//   1:  LDI  R1, 3
//   2:  ADD  R0, R1        ; R0 = 8
//   3:  LDI  R2, 10        ; R2 = address 10
//   4:  STORE R0, [R2]     ; Mem[10] = 8
//   5:  LDI  R3, 0
//   6:  LOAD R3, [R2]      ; R3 = Mem[10] = 8
//   7:  SUB  R3, R1        ; R3 = 8 - 3 = 5
//   8:  AND  R3, R0        ; R3 = 5 & 8 = 0
//   9:  LDI  R0, 1
//   10: OR   R3, R0        ; R3 = 0 | 1 = 1
//   11: NOT  R3            ; R3 = ~1  = 14 (1110)
//   12: JZ   R3, 15        ; R3 != 0, no jump taken
//   13: NOP
//   14: NOP
//   15: HALT
// ============================================================
module imem(
    input  [3:0]  pc,
    output [11:0] instr
);

    reg [11:0] mem [0:15];

    initial begin
        mem[0]  = 12'b0001_00_00_0101; // LDI  R0, 5
        mem[1]  = 12'b0001_01_00_0011; // LDI  R1, 3
        mem[2]  = 12'b0010_00_01_0000; // ADD  R0, R1
        mem[3]  = 12'b0001_10_00_1010; // LDI  R2, 10
        mem[4]  = 12'b1001_10_00_0000; // STORE R0, [R2]
        mem[5]  = 12'b0001_11_00_0000; // LDI  R3, 0
        mem[6]  = 12'b1000_11_10_0000; // LOAD R3, [R2]
        mem[7]  = 12'b0011_11_01_0000; // SUB  R3, R1
        mem[8]  = 12'b0100_11_00_0000; // AND  R3, R0
        mem[9]  = 12'b0001_00_00_0001; // LDI  R0, 1
        mem[10] = 12'b0101_11_00_0000; // OR   R3, R0
        mem[11] = 12'b0111_11_00_0000; // NOT  R3
        mem[12] = 12'b1011_11_00_1111; // JZ   R3, 15
        mem[13] = 12'b0000_00_00_0000; // NOP
        mem[14] = 12'b0000_00_00_0000; // NOP
        mem[15] = 12'b1111_00_00_0000; // HALT
    end

    assign instr = mem[pc];

endmodule
