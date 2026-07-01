// ============================================================
// alu4.v -- 4-bit Arithmetic Logic Unit
// ============================================================
// alu_op encoding:
//   000 = ADD   result = a + b
//   001 = SUB   result = a - b
//   010 = AND   result = a & b
//   011 = OR    result = a | b
//   100 = XOR   result = a ^ b
//   101 = NOT   result = ~a          (unary, b ignored)
//   110 = PASS  result = b           (used to route immediates)
//   111 = (unused, defaults to 0)
// ============================================================
module alu4(
    input  [3:0] a,
    input  [3:0] b,
    input  [2:0] alu_op,
    output reg [3:0] result,
    output       zero        // 1 if result == 0
);

    always @(*) begin
        case (alu_op)
            3'b000: result = a + b;   // ADD
            3'b001: result = a - b;   // SUB
            3'b010: result = a & b;   // AND
            3'b011: result = a | b;   // OR
            3'b100: result = a ^ b;   // XOR
            3'b101: result = ~a;      // NOT
            3'b110: result = b;       // PASS (immediate load)
            default: result = 4'b0000;
        endcase
    end

    assign zero = (result == 4'b0000);

endmodule
