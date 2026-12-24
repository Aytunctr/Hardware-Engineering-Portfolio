`timescale 1ns/1ps

module fifo_tb_array;

    // --------------------------
    // Parameters
    // --------------------------
    localparam DEPTH = 16;       // Küçük test için
    localparam WIDTH = 16;

    // --------------------------
    // Signals
    // --------------------------
    logic clk = 0;
    logic rst_n;
    logic [WIDTH-1:0] datain;
    logic [WIDTH-1:0] dataout;
    logic [$clog2(DEPTH):0] datacount;
    logic wren, rden;
    logic full, empty;

    // --------------------------
    // DUT
    // --------------------------
    fifoexample #(DEPTH, WIDTH) dut (
        .rst_n(rst_n),
        .clk(clk),
        .datain(datain),
        .dataout(dataout),
        .datacount(datacount),
        .wren(wren),
        .rden(rden),
        .full(full),
        .empty(empty)
    );

    // --------------------------
    // Clock
    // --------------------------
    always #5 clk = ~clk;

    // --------------------------
    // Golden FIFO (array version)
    // --------------------------
    logic [WIDTH-1:0] golden_fifo[0:DEPTH-1];
    integer gf_head = 0;
    integer gf_tail = 0;
    integer gf_count = 0;

    // --------------------------
    // Tasks
    // --------------------------
    task write_fifo(input logic [WIDTH-1:0] data);
        if (!full) begin
            wren = 1;
            datain = data;
        end else begin
            wren = 0; // write ignored
        end
    endtask

    task read_fifo;
        if (!empty) rden = 1;
        else rden = 0;
    endtask

    // --------------------------
    // Push / Pop helpers
    // --------------------------
    task gf_push(input logic [WIDTH-1:0] data);
        if (gf_count < DEPTH) begin
            golden_fifo[gf_tail] = data;
            gf_tail = (gf_tail + 1) % DEPTH;
            gf_count = gf_count + 1;
        end
    endtask

    function logic [WIDTH-1:0] gf_front;
        gf_front = golden_fifo[gf_head];
    endfunction

    task gf_pop;
        if (gf_count > 0) begin
            gf_head = (gf_head + 1) % DEPTH;
            gf_count = gf_count - 1;
        end
    endtask

    // --------------------------
    // Test sequence
    // --------------------------
    initial begin
        $dumpfile("fifo_array.vcd");
        $dumpvars(0, fifo_tb_array);

        // Reset
        rst_n = 0; wren = 0; rden = 0; datain = 0;
        repeat (10) @(posedge clk);
        rst_n = 1;
        $display("=== FIFO TEST START ===");

        // --- Fill FIFO ---
        $display("--- Fill FIFO ---");
        for (int i=0; i<DEPTH; i++) begin
            write_fifo(i + 100);
            @(posedge clk);
            if (wren) gf_push(datain);
        end
        wren = 0;
        if (!full) $error("FIFO should be full! datacount=%0d", datacount);
        $display("FIFO full check passed. datacount=%0d", datacount);

        // --- Overflow attempt ---
        $display("--- Overflow attempt ---");
        write_fifo(16'hDEAD);
        @(posedge clk);
        if (datacount > DEPTH) $error("Overflow! datacount=%0d", datacount);

        // --- Drain FIFO ---
        $display("--- Drain FIFO ---");
        while (!empty) begin
            read_fifo();
            @(posedge clk);
            if (rden) begin
                if (dataout !== gf_front())
                    $error("Data mismatch! expected=%0h got=%0h", gf_front(), dataout);
                gf_pop();
            end
        end
        rden = 0;
        if (!empty) $error("FIFO should be empty! datacount=%0d", datacount);
        $display("FIFO empty check passed.");

        // --- Simultaneous read/write ---
        $display("--- Simultaneous read/write ---");
        // Fill half
        for (int i=0; i<DEPTH/2; i++) begin
            write_fifo(i+200);
            @(posedge clk);
            if (wren) gf_push(datain);
        end
        wren = 0; rden = 0;

        // 50 cycles read+write
        repeat (50) begin
            write_fifo($urandom_range(0,65535));
            read_fifo();
            @(posedge clk);
            if (wren) gf_push(datain);
            if (rden) begin
                if (dataout !== gf_front())
                    $error("Data mismatch! expected=%0h got=%0h", gf_front(), dataout);
                gf_pop();
            end
            if (datacount !== gf_count)
                $error("datacount mismatch! datacount=%0d gf_count=%0d", datacount, gf_count);
        end
        wren = 0; rden = 0;

        // --- Random traffic ---
        $display("--- Random traffic ---");
        repeat (200) begin
            write_fifo($urandom_range(0,65535));
            read_fifo();
            @(posedge clk);
            if (wren) gf_push(datain);
            if (rden && gf_count>0) begin
                if (dataout !== gf_front())
                    $error("Data mismatch! expected=%0h got=%0h", gf_front(), dataout);
                gf_pop();
            end
        end

        $display("=== FIFO TEST COMPLETE ===");
        $finish;
    end

endmodule
