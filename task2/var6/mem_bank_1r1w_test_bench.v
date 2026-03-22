// Вольский Богдан Б01-401 Вариант 6 - имплементация массива памяти с 1 портом чтения и 1 портом записи

`timescale 1ns/1ps

module mem_bank_1r1w_test_bench();
    localparam DATA_WIDTH = 8;
    localparam ADDR_WIDTH = 4;

    reg                     clk_i;
    reg                     arstn_i;
    reg                     wr_en_i;
    reg  [ADDR_WIDTH-1:0]   waddr_i;
    reg  [DATA_WIDTH-1:0]   wdata_i;
    reg                     rd_en_i;
    reg  [ADDR_WIDTH-1:0]   raddr_i;
    wire [DATA_WIDTH-1:0]   rdata_o;

    integer seed = 42;
    integer i;

    mem_bank_1r1w #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) mem_bank_1r1w (
        .clk_i   (clk_i),
        .arstn_i (arstn_i),
        .wr_en_i (wr_en_i),
        .waddr_i (waddr_i),
        .wdata_i (wdata_i),
        .rd_en_i (rd_en_i),
        .raddr_i (raddr_i),
        .rdata_o (rdata_o)
    );

    // CLK generator with 10ns period
    always begin
        clk_i = 1'b0; #5;
        clk_i = 1'b1; #5;
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;

        // Reset block
        arstn_i = 1'b1;
        wr_en_i = 0;
        rd_en_i = 0;

        @(posedge clk_i); #0.5;
        // set reset to 0
        arstn_i = 1'b0;
        #13;
        @(posedge clk_i); #0.5;
        // release reset
        arstn_i = 1'b1;

        // WRITE CASE
        for (i = 0; i < 8; i = i + 1) begin
            @(posedge clk_i); #0.5;
            // turn on WRITE
            wr_en_i = 1'b1;
            waddr_i = i;
            wdata_i = $urandom(seed);
        end

        // READ CASE
        @(posedge clk_i); #0.5;
        // turn off WRITE
        wr_en_i = 1'b0;
        for (i = 0; i < 8; i = i + 1) begin
            @(posedge clk_i); #0.5;
            // turn on READ
            rd_en_i = 1'b1;
            raddr_i = i;
        end

        // READ AND WRITE CASE
        @(posedge clk_i); #0.5;
        wr_en_i = 1'b1;     // WRITE
        rd_en_i = 1'b1;     // READ
        waddr_i = 4'hA;     // WRITE TO  addr А (b1010)
        raddr_i = 4'hA;     // READ FROM addr А (b1010)
        wdata_i = 8'hFF;    // DATA FF (b11111111) shows that we didn't use old "trash" data

        // HOLD DATA CASE (rd_en_i = 0)
        @(posedge clk_i); #0.5;
        // turn off read
        rd_en_i = 1'b0;
        // change read addr (FF here)
        raddr_i = 4'h0;

        #20;
        $finish;
    end
endmodule