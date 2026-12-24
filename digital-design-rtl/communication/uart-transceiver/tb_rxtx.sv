`timescale 1ns / 1ps

module tb_uart_stress;

    // --- Sinyaller ---
    logic CLK;
    logic RST_N;
    logic [15:0] CLK_DIV;
    
    // TX (Gonderici) Tarafi
    logic [7:0] tx_data_in;
    logic tx_en;
    logic tx_done;
    logic tx_line;

    // RX (Alici) Tarafi
    logic rx_done;
    logic [7:0] rx_captured_data; // RXBuffer'i anlik yakalamak icin
    
    // Istatistikler
    int pass_count = 0;
    int error_count = 0;
    int test_count = 0;

    // --- Modulleri Bagla (Loopback: TX_LINE -> RX_LINE) ---
    uart_tx uut_tx (
        .CLK(CLK),
        .RST_N(RST_N),
        .CLK_DIV(CLK_DIV),
        .DATA_IN(tx_data_in),
        .TX_EN(tx_en),
        .DONE(tx_done),
        .TX_LINE(tx_line)
    );

    uart_rx uut_rx (
        .CLK(CLK),
        .RST_N(RST_N),
        .CLK_DIV(CLK_DIV),
        .RX_LINE(tx_line), // TX cikisi direkt RX girisine!
        .DONE(rx_done)
    );

    // --- Clock Olustur (100 MHz gibi davranalim: 10ns) ---
    initial CLK = 0;
    always #5 CLK = ~CLK;

    // --- Hata Yakalama Gorevi ---
    // RX Done oldugu an veriyi kontrol eder.
    task check_data(input [7:0] expected_data);
        begin
            // RX'in bitmesini bekle (Time-out korumasi ile)
            fork : wait_logic
                begin
                    wait(rx_done);
                end
                begin
                    // Eger RX 20 frame suresince cevap vermezse hata ver
                    repeat(CLK_DIV * 20) @(posedge CLK);
                    $display("[%0t] TIMEOUT! RX cevap vermedi.", $time);
                    error_count++;
                    disable wait_logic;
                end
            join_any
            disable wait_logic;

            // Veriyi karsilastir (White-box testing: uut_rx.RXBUFFER'a erisiyoruz)
            if (uut_rx.RXBUFFER === expected_data) begin
                $display("[%0t] [OK] Gonderilen: 0x%h, Alinan: 0x%h", $time, expected_data, uut_rx.RXBUFFER);
                pass_count++;
            end else begin
                $error("[%0t] [HATA] Gonderilen: 0x%h, AMA Alinan: 0x%h", $time, expected_data, uut_rx.RXBUFFER);
                error_count++;
            end
            test_count++;
        end
    endtask

    // --- Veri Gonderme Gorevi ---
    task send_byte(input [7:0] data);
        begin
            tx_data_in = data;
            tx_en = 1;
            @(posedge CLK);
            tx_en = 0;
            
            // Simdi kontrol taskini cagir (paralel degil, sirali kontrol ediyoruz burada)
            check_data(data);
            
            // TX'in "DONE" olmasini bekle ki yeni veriyi ustune bindirmeyelim
            wait(tx_done);
            
            // Iki paket arasi minimal bosluk (Back-to-back stress icin kisa tutuyoruz)
            repeat(10) @(posedge CLK); 
        end
    endtask

    // --- SENARYO ---
    initial begin
        // 1. GTKWave Ayarlari
        $dumpfile("uart_stress.vcd");
        $dumpvars(0, tb_uart_stress);
        
        // 2. Baslangic
        $display("-------------------------------------------");
        $display("--- UART STRESS TESTI BASLIYOR ---");
        $display("-------------------------------------------");
        
        RST_N = 0;
        tx_en = 0;
        tx_data_in = 0;
        CLK_DIV = 16'd20; // Hizli simulasyon icin kucuk deger
        
        repeat(10) @(posedge CLK);
        RST_N = 1;
        repeat(10) @(posedge CLK);

        // 3. KOSE TASLARI (Corner Cases)
        $display("\n--- BOLUM 1: Kritik Degerler ---");
        send_byte(8'h00); // Hepsi 0 (Start bit ile karisabilir mi?)
        send_byte(8'hFF); // Hepsi 1 (Stop bit ile karisabilir mi?)
        send_byte(8'h55); // 01010101 (Maksimum frekans degisimi)
        send_byte(8'hAA); // 10101010 (Tersi)

        // 4. RANDOM BOMBALAMA (Stress Test)
        $display("\n--- BOLUM 2: Random Bombardiman (50 Paket) ---");
        for (int i = 0; i < 50; i++) begin
            logic [7:0] rand_data;
            rand_data = $urandom_range(0, 255);
            send_byte(rand_data);
        end

        // 5. SONUC RAPORU
        $display("\n-------------------------------------------");
        $display("--- TEST RAPORU ---");
        $display("TOPLAM TEST : %0d", test_count);
        $display("BASARILI    : %0d", pass_count);
        $display("HATALI      : %0d", error_count);
        
        if (error_count == 0) begin
             $display("\nSONUC: BASARILI! TUM TESTLER HATASIZ TAMAMLANDI.");
        end else begin
             $display("\nSONUC: TEST BASARISIZ. HATALARA BAK.");
        end
        $display("-------------------------------------------");
        
        $finish;
    end

endmodule