// ============================================================
// dmem.v -- Data Memory: 16 locations x 4-bit data
// ============================================================
module dmem(
    input        clk,
    input        mem_write,
    input        mem_read,
    input  [3:0] addr,
    input  [3:0] wr_data,
    output [3:0] rd_data
);

    reg [3:0] mem [0:15];
    integer i;

    initial begin
        for (i = 0; i < 16; i = i + 1)
            mem[i] = 4'b0000;
    end

    // Synchronous write
    always @(posedge clk) begin
        if (mem_write)
            mem[addr] <= wr_data;
    end

    // Combinational read (simple single-cycle design)
    assign rd_data = mem_read ? mem[addr] : 4'b0000;

endmodule
