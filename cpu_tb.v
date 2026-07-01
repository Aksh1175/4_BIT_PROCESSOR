// ============================================================
// cpu_tb.v -- Testbench for the 4-bit CPU
// ============================================================
// Generates clock/reset, runs the CPU until HALT, dumps a VCD
// waveform file, and prints a human-readable trace of every
// instruction executed plus the final register/memory state.
// ============================================================
`timescale 1ns/1ps

module cpu_tb;

    reg clk;
    reg rst;

    wire halted;
    wire [3:0]  pc;
    wire [11:0] instr;
    wire [3:0]  alu_result;
    wire [3:0]  r0, r1, r2, r3;

    cpu_top DUT (
        .clk(clk),
        .rst(rst),
        .halted(halted),
        .pc_out(pc),
        .instr_out(instr),
        .alu_result_out(alu_result),
        .r0_out(r0),
        .r1_out(r1),
        .r2_out(r2),
        .r3_out(r3)
    );

    // ---------------- Clock generation: 10ns period ----------------
    initial clk = 0;
    always #5 clk = ~clk;

    // ---------------- Reset ----------------
    initial begin
        rst = 1;
        #12;          // hold reset across a couple of clock edges
        rst = 0;
    end

    // ---------------- Waveform dump ----------------
    initial begin
        $dumpfile("cpu_wave.vcd");
        $dumpvars(0, cpu_tb);
    end

    // ---------------- Instruction trace ----------------
    function [8*6-1:0] opname;
        input [3:0] op;
        begin
            case (op)
                4'b0000: opname = "NOP   ";
                4'b0001: opname = "LDI   ";
                4'b0010: opname = "ADD   ";
                4'b0011: opname = "SUB   ";
                4'b0100: opname = "AND   ";
                4'b0101: opname = "OR    ";
                4'b0110: opname = "XOR   ";
                4'b0111: opname = "NOT   ";
                4'b1000: opname = "LOAD  ";
                4'b1001: opname = "STORE ";
                4'b1010: opname = "JMP   ";
                4'b1011: opname = "JZ    ";
                4'b1111: opname = "HALT  ";
                default: opname = "??????";
            endcase
        end
    endfunction

    always @(posedge clk) begin
        if (!rst) begin
            $display("t=%0t | PC=%2d | instr=%b (%0s) | R0=%2d R1=%2d R2=%2d R3=%2d | ALU=%2d",
                      $time, pc, instr, opname(instr[11:8]), r0, r1, r2, r3, alu_result);
        end
    end

    // ---------------- Run until HALT (with safety timeout) ----------------
    integer cycles;
    initial begin
        cycles = 0;
        wait (rst == 0);
        while (!halted && cycles < 100) begin
            @(posedge clk);
            cycles = cycles + 1;
        end

        // allow the HALT cycle itself to be printed
        @(posedge clk);

        $display("--------------------------------------------------------------");
        if (halted)
            $display("CPU HALTED after %0d cycles.", cycles);
        else
            $display("TIMEOUT: CPU did not halt within %0d cycles!", cycles);

        $display("Final register state: R0=%0d R1=%0d R2=%0d R3=%0d",
                  r0, r1, r2, r3);
        $display("Final data memory[10] (expected 8): %0d", DUT.DMEM.mem[10]);
        $display("--------------------------------------------------------------");

        $finish;
    end

endmodule
