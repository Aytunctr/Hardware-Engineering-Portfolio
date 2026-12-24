`timescale 1ns / 1ps

module clocktest_tb();

    // 1. Sinyal Tanimlamalari
    logic clk_tb;
    logic rst_tb;
    logic [1:0] limit_tb;
    logic [1:0] s_tb;

    // 2. Tasarimin Baglanmasi (DUT)
    clocktest DUT (
        .clk(clk_tb),
        .rst(rst_tb),
        .limit(limit_tb),
        .s(s_tb)
    );

    // --- GTKWave Icin Gerekli Ekleme ---
    initial begin
        $dumpfile("clocktest_sim.vcd"); // Dalga formu dosyasının adı
        $dumpvars(0, clocktest_tb);      // Bu modüldeki tüm sinyalleri kaydet
    end
    // ----------------------------------

    // 3. Saat Ureteci (10ns Periyot)
    initial begin
        clk_tb = 0;
        forever #5 clk_tb = ~clk_tb;
    end

    // 4. Test Senaryosu
    initial begin
        // Baslangic Durumu
        rst_tb = 0;
        limit_tb = 2'b10; 
        
        $display("--- Test Basliyor ---");
        $monitor("Zaman: %0t | rst: %b | limit: %d | s: %d", $time, rst_tb, limit_tb, s_tb);

        #15 rst_tb = 1;

        // Senaryo 1: Limit 2
        #40; 

        // Senaryo 2: Limit 1
        $display("--- Limit degisiyor: 1 ---");
        limit_tb = 2'b01;
        #30;

        // Senaryo 3: Limit 3
        $display("--- Limit degisiyor: 3 ---");
        limit_tb = 2'b11;
        #50;

        // Senaryo 4: Sayarken Reset Atma
        $display("--- Sayarken Reset (rst=0) ---");
        #7; rst_tb = 0; 
        #10; rst_tb = 1; 

        #40;
        $display("--- Test Tamamlandi ---");
        $finish;
    end

endmodule