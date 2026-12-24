`timescale 1ns/1ps

module ramexample_tb;

  // Parameters
  localparam RAM_WIDTH = 16;
  localparam RAM_DEPTH = 1024;
  localparam ADDR_W    = $clog2(RAM_DEPTH);

  // DUT signals
  logic clk;
  logic wr_en;
  logic rd_en;
  logic [ADDR_W-1:0] address;
  logic [RAM_WIDTH-1:0] data_in;
  logic [RAM_WIDTH-1:0] data_out;

  // DUT instantiation
  ramexample #(
    .RAM_WIDHT(RAM_WIDTH),
    .RAM_DEPTH(RAM_DEPTH)
  ) dut (
    .clk      (clk),
    .wr_en    (wr_en),
    .rd_en    (rd_en),
    .address  (address),
    .data_in  (data_in),
    .data_out (data_out)
  );

  // -------------------------
  // Clock generation (100 MHz)
  // -------------------------
  always #5 clk = ~clk; // 10ns period

  // -------------------------
  // Test sequence
  // -------------------------
  initial begin
    // Initialize signals
    clk      = 0;
    wr_en    = 0;
    rd_en    = 0;
    address  = 0;
    data_in  = 0;

    // Dump waveform
    $dumpfile("ramexample_tb.vcd");
    $dumpvars(0, ramexample_tb);

    // Wait a few cycles
    repeat (2) @(posedge clk);

    // ---- WRITE TEST ----
    $display("---- RAM WRITE TEST ----");
    write_mem(10, 16'hAAAA);
    write_mem(20, 16'h1234);
    write_mem(30, 16'hDEAD);

    // ---- READ TEST ----
    $display("---- RAM READ TEST ----");
    read_mem(10);
    @(posedge clk);
    $display("ADDR=10 DATA=0x%h (expect AAAA)", data_out);

    read_mem(20);
    @(posedge clk);
    $display("ADDR=20 DATA=0x%h (expect 1234)", data_out);

    read_mem(30);
    @(posedge clk);
    $display("ADDR=30 DATA=0x%h (expect DEAD)", data_out);

    // ---- WRITE/READ SAME ADDRESS ----
    $display("---- WRITE/READ SAME ADDRESS ----");
    write_mem(40, 16'hBEEF);
    read_mem(40);
    @(posedge clk);
    $display("ADDR=40 DATA=0x%h (expect BEEF)", data_out);

    $display("---- TEST DONE ----");
    #20;
    $finish;
  end

  // -------------------------
  // Tasks for write and read
  // -------------------------
  task write_mem(input [ADDR_W-1:0] addr, input [RAM_WIDTH-1:0] data);
    begin
      @(posedge clk);
      wr_en   <= 1'b1;
      rd_en   <= 1'b0;
      address <= addr;
      data_in <= data;

      @(posedge clk);
      wr_en   <= 1'b0;
    end
  endtask

  task read_mem(input [ADDR_W-1:0] addr);
    begin
      @(posedge clk);
      wr_en   <= 1'b0;
      rd_en   <= 1'b1;
      address <= addr;

      @(posedge clk);
      rd_en   <= 1'b0;
    end
  endtask

endmodule
