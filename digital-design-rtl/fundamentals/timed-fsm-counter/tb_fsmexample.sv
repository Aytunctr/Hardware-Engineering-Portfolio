`timescale 1ns / 1ps

module fsmexample_tb();

    // 1. Sinyal Tanımlamaları
    logic clk;
    logic rst_n;
    logic [4:0] counter;
    
    // Hata çözümü için ara sinyal:
    // uut içindeki enum tipini burada da tanımlıyoruz veya 
    // direkt 2-bit logic olarak alıyoruz.
    logic [1:0] current_state_wire;

    // 2. Modülün Bağlanması (UUT)
    fsmexample uut (
        .clk(clk),
        .rst_n(rst_n),
        .counter(counter)
    );

    // HATA ÇÖZÜMÜ: Sürekli atama (Continuous Assignment)
    // uut içindeki state'i bu lokal kabloya bağlıyoruz.
    assign current_state_wire = uut.state;

    // 3. Clock Üretimi
    always begin
        clk = 0; #5;
        clk = 1; #5;
    end

    // 4. Test Senaryosu
    initial begin
        rst_n = 0;
        #20;
        rst_n = 1;

        #1000;
        $display("Simulasyon tamamlandi.");
        $finish;
    end

    // 5. Monitör (Hatasız versiyon)
    initial begin
        // Artık direkt basit bir sinyal (net) izlediği için hata vermez.
        $monitor("Zaman: %0t | State: %d | Counter: %d", 
                 $time, current_state_wire, counter);
    end

endmodule