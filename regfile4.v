// ============================================================
// regfile4.v -- Register File: 4 registers (R0-R3), 4 bits wide
// ============================================================
// Two asynchronous read ports (Rd, Rs) and one synchronous
// write port, written on the rising edge of clk when we_en=1.
// ============================================================
module regfile4(
    input        clk,
    input        rst,
    input        we_en,        // write enable
    input  [1:0] rd_addr,      // destination register address (also read port 1)
    input  [1:0] rs_addr,      // source register address (read port 2)
    input  [3:0] wr_data,      // data to write into rd_addr
    output [3:0] rd_data,      // current value held in rd_addr (read)
    output [3:0] rs_data       // current value held in rs_addr (read)
);

    reg [3:0] regs [0:3];  // R0, R1, R2, R3
    integer i;

    // Asynchronous (combinational) read
    assign rd_data = regs[rd_addr];
    assign rs_data = regs[rs_addr];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 4; i = i + 1)
                regs[i] <= 4'b0000;
        end else if (we_en) begin
            regs[rd_addr] <= wr_data;
        end
    end

endmodule
