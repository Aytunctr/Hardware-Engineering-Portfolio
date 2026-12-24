`timescale 1ns / 1ps

module tb_uartfsmexample;

    // --------------------------------------------------------
    // 1. Sinyal Tanımlamaları
    // --------------------------------------------------------
    logic CLK;
    logic RST_N;
    logic RX_LINE;          
    logic TX_LINE;          
    logic [7:0] received_data;
    logic LED1;
    logic LED2;

    // UART Parametreleri (115200 Baud @ 50MHz)
    localparam BIT_PERIOD = 8680; 
    localparam CLK_PERIOD = 20;   // 50 MHz

    // --------------------------------------------------------
    // 2. DUT (Device Under Test) Çağırma
    // --------------------------------------------------------
    uartfsmexample dut (
        .CLK(CLK),
        .RST_N(RST_N),
        .RX_LINE(RX_LINE),
        .TX_LINE(TX_LINE),
        .received_data(received_data),
        .LED1(LED1),
        .LED2(LED2)
    );

    // --------------------------------------------------------
    // 3. Saat Sinyali Üretimi
    // --------------------------------------------------------
    initial CLK = 0;
    always #(CLK_PERIOD/2) CLK = ~CLK;

    // --------------------------------------------------------
    // 4. Test Görevleri (Tasks)
    // --------------------------------------------------------

    // Bilgisayar (PC) rolünü oynayan task
    task uart_send_byte(input logic [7:0] data);
        integer i;
        begin
            $display("[PC -> FPGA] Gönderiliyor: Hex: %h, Karakter: %s, Zaman: %t", data, data, $time);
            
            // Start Bit (0)
            RX_LINE = 0;
            #(BIT_PERIOD);

            // Data Bits (LSB to MSB)
            for (i = 0; i < 8; i = i + 1) begin
                RX_LINE = data[i];
                #(BIT_PERIOD);
            end

            // Stop Bit (1)
            RX_LINE = 1;
            #(BIT_PERIOD);
            
            #(10000); // İşlem payı
        end
    endtask

    // FPGA'dan gelen cevabı dinleyen task
    task check_tx_response(input logic [7:0] expected_char);
        logic [7:0] captured_data;
        integer i;
        begin
            wait(TX_LINE == 0); // Start bit bekle
            #(BIT_PERIOD + (BIT_PERIOD/2)); // Bitin ortasına git

            for (i = 0; i < 8; i = i + 1) begin
                captured_data[i] = TX_LINE;
                #(BIT_PERIOD);
            end

            $display("[FPGA -> PC] Yakalanan Veri: %s (Hex: %h)", captured_data, captured_data);

            if (captured_data == expected_char)
                $display(">>> BAŞARILI: Beklenen cevap '%s' alındı.", expected_char);
            else
                $display(">>> HATA: Beklenen '%s', Alınan '%s'", expected_char, captured_data);
        end
    endtask

    // --------------------------------------------------------
    // 5. Ana Test Senaryosu
    // --------------------------------------------------------
    initial begin
        $dumpfile("uart_simulation.vcd");
        $dumpvars(0, tb_uartfsmexample);

        RST_N = 0;
        RX_LINE = 1; // Idle state
        
        #(100);
        RST_N = 1;
        $display("---------------------------------------------------");
        $display("--- UART FSM TEST BAŞLIYOR ---");
        $display("---------------------------------------------------");
        #(100);

        // TEST 1: '3' Gönder -> LED1
        $display("\n--- TEST 1: '3' (0x33) Gönderimi ---");
        uart_send_byte(8'h3);
        
        if (LED1 === 1 && LED2 === 0) 
            $display(">>> DURUM: LED1 Yandı (Doğru)");
        else 
            $display(">>> HATA: LED1 Yanmalıydı! (LED1=%b, LED2=%b)", LED1, LED2);

        // TEST 2: '4' Gönder -> LED2
        $display("\n--- TEST 2: '4' (0x34) Gönderimi ---");
        uart_send_byte(8'h4);
        
        if (LED2 === 1 && LED1 === 0) 
            $display(">>> DURUM: LED2 Yandı (Doğru)");
        else 
            $display(">>> HATA: LED2 Yanmalıydı! (LED1=%b, LED2=%b)", LED1, LED2);

        // TEST 3: '5' Gönder -> TX "O"
        $display("\n--- TEST 3: '5' (0x35) Gönderimi ---");
        
        fork 
            begin
                uart_send_byte(8'h5);
            end
            begin
                check_tx_response("O"); 
            end
        join

        // TEST 4: '9' Gönder -> Default (Her ikisi yanar)
        $display("\n--- TEST 4: '9' (0x39) Gönderimi (Default Durum) ---");
        uart_send_byte(8'h9);
        
        if (LED1 === 1 && LED2 === 1) 
            $display(">>> DURUM: Her iki LED Yandı (Doğru)");
        else 
            $display(">>> HATA: Her iki LED yanmalıydı!");

        #(1000);
        $display("\n---------------------------------------------------");
        $display("--- TEST TAMAMLANDI ---");
        $finish;
    end

endmodule