// Вольский Богдан Б01-401 Вариант 6 - имплементация массива памяти с 1 портом чтения и 1 портом записи

module mem_bank_1r1w #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 4
)(
    input                         clk_i,    // CLK
    input                         arstn_i,  // Asynchronous active-low reset
    input                         wr_en_i,  // Write Enable
    input      [ADDR_WIDTH-1:0]   waddr_i,  // Addr bus
    input      [DATA_WIDTH-1:0]   wdata_i,  // Data bus
    input                         rd_en_i,  // Read Enable
    input      [ADDR_WIDTH-1:0]   raddr_i,  // Read Addr
    output reg [DATA_WIDTH-1:0]   rdata_o   // reg means that rdata_o will stored in D-Flip-Flop
);

    // 1 << ADDR_WIDTH equals 2**ADDR_WIDTH = 2**4 = 16.
    localparam DEPTH = 1 << ADDR_WIDTH;

    // Memory declaration
    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Runs at CLK posedge or arstn negedge (0 -> 1 transition)
    always @(posedge clk_i or negedge arstn_i) begin

        if (!arstn_i) begin
            // if reset == 0 Write zeroes to output register. MEM IS UNTOUCHABLE BY CONDITION.
            rdata_o <= {DATA_WIDTH{1'b0}};

        // else common mode by clk posedge
        end else begin

            // WRITE on TRUE write signal
            if (wr_en_i) begin
                mem[waddr_i] <= wdata_i;
            end

            // READ on TRUE read signal
            if (rd_en_i) begin
                // In READ and WRITE case (read from bus) we will use bypass
                if (wr_en_i && (waddr_i == raddr_i)) begin
                    // bypass from input bus to ouput
                    rdata_o <= wdata_i;
                end else begin
                    // common case, just READ
                    rdata_o <= mem[raddr_i];
                end
            end
        end
    end
endmodule