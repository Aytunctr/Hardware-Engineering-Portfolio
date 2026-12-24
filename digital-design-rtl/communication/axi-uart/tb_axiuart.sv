`timescale 1ns / 1ps

module tb_axifsm;

    // -------------------------------------------------------------------------
    // 1. SİNYAL TANIMLARI
    // -------------------------------------------------------------------------
    logic CLK;
    logic RST_N;

    // Write Address
    logic [7:0] s_axi_awaddr;
    logic awvalid;
    logic awready;

    // Write Data
    logic [15:0] s_axi_wdata;
    logic wvalid;
    logic wready;

    // Write Response
    logic [1:0] s_axi_bresp;
    logic s_axi_bvalid;
    logic s_axi_bready;

    // Read Address
    logic [7:0] s_axi_araddr;
    logic s_axi_arvalid;
    logic s_axi_arready;

    // Read Data
    logic [7:0] s_axi_rdata;
    logic s_axi_rvalid;
    logic s_axi_rready;

    // UART
    logic TX_LINE;
    logic RX_LINE;

    // -------------------------------------------------------------------------
    // 2. PARAMETRELER (100MHz Clock, 9600 Baud)
    // -------------------------------------------------------------------------
    localparam CLK_PERIOD = 10;          // 10ns
    localparam BAUD_DIV   = 417;         // 100MHz / 9600 approx
    localparam BIT_PERIOD = CLK_PERIOD * BAUD_DIV; // 4170ns

    // Register Adresleri
    localparam ADDR_CPB = 8'd0;
    localparam ADDR_STP = 8'd4;
    localparam ADDR_RDR = 8'd8;
    localparam ADDR_CFG = 8'd10;
    localparam ADDR_TDR = 8'd12;

    // -------------------------------------------------------------------------
    // 3. DUT BAĞLANTISI
    // -------------------------------------------------------------------------
    axifsm uut (
        .CLK(CLK),
        .RST_N(RST_N),
        .s_axi_awaddr(s_axi_awaddr),
        .awvalid(awvalid),
        .awready(awready),
        .s_axi_wdata(s_axi_wdata),
        .wvalid(wvalid),
        .wready(wready),
        .s_axi_bresp(s_axi_bresp),
        .s_axi_bvalid(s_axi_bvalid),
        .s_axi_bready(s_axi_bready),
        .s_axi_araddr(s_axi_araddr),
        .s_axi_arvalid(s_axi_arvalid),
        .s_axi_arready(s_axi_arready),
        .s_axi_rdata(s_axi_rdata),
        .s_axi_rvalid(s_axi_rvalid),
        .s_axi_rready(s_axi_rready),
        .TX_LINE(TX_LINE),
        .RX_LINE(RX_LINE)
    );

    // -------------------------------------------------------------------------
    // 4. CLOCK OLUŞTURMA
    // -------------------------------------------------------------------------
    initial begin
        CLK = 0;
        forever #(CLK_PERIOD/2) CLK = ~CLK;
    end

    // -------------------------------------------------------------------------
    // 5. TEST SENARYOSU
    // -------------------------------------------------------------------------
    initial begin
        // GTKWave Çıktısı Ayarı
        $dumpfile("uart_final_test.vcd");
        $dumpvars(0, tb_axifsm);

        // Başlangıç Değerleri
        RST_N = 0;
        s_axi_awaddr = 0; awvalid = 0;
        s_axi_wdata = 0;  wvalid = 0; s_axi_bready = 0;
        s_axi_araddr = 0; s_axi_arvalid = 0; s_axi_rready = 0;
        RX_LINE = 1; // UART Idle High

        $display("-------------------------------------------");
        $display("--- AXI FSM UART TEST BASLIYOR ---");
        $display("-------------------------------------------");

        // Reset
        #(100);
        RST_N = 1;
        #(100);
        $display("[INFO] Reset Kaldirildi.");

        // --- TEST 1: BAUD RATE AYARLA (Yazma Testi) ---
        $display("[TEST 1] CPB Register Yaziliyor: %0d", BAUD_DIV);
        axi_write(ADDR_CPB, BAUD_DIV);

        // --- TEST 2: STOP BIT AYARLA ---
        $display("[TEST 2] STP Register Yaziliyor: 1");
        axi_write(ADDR_STP, 16'd1);

        // --- TEST 3: UART TX GÖNDERİMİ ---
        $display("[TEST 3] TDR Register'a 'K' (0x4B) yaziliyor... TX Baslamali.");
        axi_write(ADDR_TDR, 16'h004B);

        // TX'in tamamlanması için bekle (10 bit süresi + biraz pay)
        $display("[INFO] TX islemi icin bekleniyor (%0d ns)...", BIT_PERIOD * 11);
        #(BIT_PERIOD * 11);
        
        // --- TEST 4: UART RX ALIMI (Loopback Simülasyonu) ---
        $display("[TEST 4] RX Hattindan 'A' (0x41) verisi gonderiliyor...");
        uart_rx_stimulus(8'h41);

        // Modülün veriyi işlemesi için az bekle
        #(1000);

        // --- TEST 5: OKUMA YAP (RDR Register) ---
        $display("[TEST 5] RDR Register (Adres 8) Okunuyor...");
        axi_read(ADDR_RDR);

        if (s_axi_rdata == 8'h41) 
            $display(">>> [BASARILI] Okunan Veri: 0x41");
        else 
            $display(">>> [HATA] Okunan Veri: 0x%h (Beklenen: 0x41)", s_axi_rdata);

        // --- BİTİŞ ---
        #(1000);
        $display("-------------------------------------------");
        $display("--- TEST TAMAMLANDI. VCD OLUSTURULDU ---");
        $display("-------------------------------------------");
        $finish;
    end

    // -------------------------------------------------------------------------
    // TASKLAR (Yardımcı Fonksiyonlar)
    // -------------------------------------------------------------------------

    // AXI WRITE TASK (B-Channel Handshake Dahil)
    task axi_write(input [7:0] addr, input [15:0] data);
        begin
            @(posedge CLK);
            // Adres ve Veriyi Bas, Validleri Aç
            s_axi_awaddr = addr; awvalid = 1;
            s_axi_wdata  = data; wvalid  = 1;
            
            // FSM'nin IDLE'dan çıkıp işlemi almasını bekle (awready düşer)
            wait(awready == 0);
            
            @(posedge CLK);
            // Validleri çek
            awvalid = 0; wvalid = 0;

            // FSM RESPONSE state'ine gelene kadar bekle (bvalid 1 olur)
            wait(s_axi_bvalid == 1);
            
            // Cevabı kabul et (Handshake)
            s_axi_bready = 1;
            @(posedge CLK);
            s_axi_bready = 0; // İşlem bitti

            // IDLE'a dönmesini bekle
            wait(awready == 1);
            #(20);
        end
    endtask

    // AXI READ TASK
    task axi_read(input [7:0] addr);
        begin
            @(posedge CLK);
            s_axi_araddr = addr; s_axi_arvalid = 1; s_axi_rready = 1;

            // İşlem kabul edilene kadar bekle
            wait(s_axi_arready == 0);
            
            @(posedge CLK);
            s_axi_arvalid = 0;

            // FSM'nin işi bitirip IDLE'a dönmesini bekle 
            // (Veri TRANSPORTATION'da rdata'ya yazılıyor, sonra IDLE'a dönüyor)
            wait(awready == 1);
            
            @(posedge CLK);
            s_axi_rready = 0;
            #(20);
        end
    endtask

    // UART RX Sinyal Üreteci (Dışarıdan gelen veri)
    task uart_rx_stimulus(input [7:0] data);
        integer i;
        begin
            // Start Bit (0)
            RX_LINE = 0;
            #(BIT_PERIOD);
            
            // Data Bits (LSB First)
            for (i=0; i<8; i=i+1) begin
                RX_LINE = data[i];
                #(BIT_PERIOD);
            end
            
            // Stop Bit (1)
            RX_LINE = 1;
            #(BIT_PERIOD);
        end
    endtask

endmodule