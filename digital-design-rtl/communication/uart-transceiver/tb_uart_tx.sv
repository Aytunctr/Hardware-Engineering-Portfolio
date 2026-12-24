`timescale 1ns/1ps

module tb_uart_tx;

    // 1. Sinyal Tanımları
    logic CLK;
    logic RST_N;
    logic [15:0] CLK_DIV;
    logic [7:0]  DATA_IN;
    logic TX_EN;
    logic DONE;
    logic TX_LINE;

    // 2. Modül Bağlantısı (DUT)
    uart_tx uut (
        .CLK(CLK),
        .RST_N(RST_N),
        .CLK_DIV(CLK_DIV),
        .DATA_IN(DATA_IN),
        .TX_EN(TX_EN),
        .DONE(DONE),
        .TX_LINE(TX_LINE)
    );

    // 3. Saat Sinyali Üretimi (10ns periyot)
    initial begin
        CLK = 0;
        forever #5 CLK = ~CLK; 
    end

    // 4. Test Senaryosu ve GTKWave Ayarları
    initial begin
        // --- GTKWAVE İÇİN KAYIT ---
        // Bu satırlar simülasyon dalgalarını dosyaya yazar.
        $dumpfile("uart_tx_wave.vcd"); 
        $dumpvars(0, tb_uart_tx);
        
        // --- BAŞLANGIÇ AYARLARI ---
        $display("Simulasyon Basliyor...");
        RST_N   = 0;
        TX_EN   = 0;
        DATA_IN = 0;
        
        // Simülasyonu hızlandırmak için CLK_DIV değerini 10 yapıyoruz.
        // Gerçek hayatta 417 olacak.
        CLK_DIV = 16'd10; 

        // Resetten Çık
        #20;
        RST_N = 1;
        #20;

        // --- SENARYO: 'M' Harfini Gönder ---
        $display("Veri Yukleniyor: 'M' (0x4D)");
        DATA_IN = 8'b01010110; 
        TX_EN   = 1;     // Emri ver
        #10;             // Bir clock bekle
        TX_EN   = 0;     // Emri çek (Pulse)

        // İşlemin bitmesini bekle
        wait(DONE == 1);
        
        $display("---------------------------------------");
        $display(" BASARILI: DONE sinyali alindi. Bitti! ");
        $display("---------------------------------------");
        
        // Dalgaları rahat görmek için biraz daha bekle
        #50;
        $finish; // Simülasyonu sonlandır
    end

endmodule