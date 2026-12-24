`timescale 1ns / 1ps

module tb_ramfifofsmexample;

    // -------------------------------------------------------------------------
    // 1. PARAMETRELER VE SINYALLER
    // -------------------------------------------------------------------------
    parameter DATA_IN = 8;
    parameter RAM_WIDTH = 8;
    parameter RAM_DEPTH = 16;
    parameter FIFORAM_WIDTH = 8;
    parameter FIFORAM_DEPTH = 16;

    logic clk;
    logic rst_n;
    logic data_valid;
    logic ram_rdy;
    logic [DATA_IN-1:0] data_in;
    logic ram_wren;
    logic ram_rden;
    logic [$clog2(RAM_DEPTH)-1:0] address;
    logic [RAM_WIDTH-1:0] ram_datain;
    logic [RAM_WIDTH-1:0] ram_dataout;
    logic fifo_wren;
    logic fifo_rden;
    logic [RAM_WIDTH-1:0] fifo_datain;
    logic [RAM_WIDTH-1:0] fifo_dataout;
    logic [$clog2(RAM_DEPTH):0] fifo_datacount;

    // Doğrulama için Testbench içinde tutulan geçici hafıza
    logic [RAM_WIDTH-1:0] shadow_memory [0:RAM_DEPTH-1];
    integer i;

    // State isimlerini stringe ceviren fonksiyon (Icarus Verilog uyumlu)
    function string get_state_name(logic [2:0] st);
        case(st)
            3'd0: return "IDLE";
            3'd1: return "RECEIVE";
            3'd2: return "WAIT";
            3'd3: return "WRITE_RAM";
            default: return "UNKNOWN";
        endcase
    endfunction

    // -------------------------------------------------------------------------
    // 2. MODÜL İNSTANCE (DUT)
    // -------------------------------------------------------------------------
    ramfifofsmexample #(
        .DATA_IN(DATA_IN),
        .RAM_WIDTH(RAM_WIDTH),
        .RAM_DEPTH(RAM_DEPTH),
        .FIFORAM_WIDTH(FIFORAM_WIDTH),
        .FIFORAM_DEPTH(FIFORAM_DEPTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .data_valid(data_valid),
        .ram_rdy(ram_rdy),
        .data_in(data_in),
        .ram_wren(ram_wren),
        .ram_rden(ram_rden),
        .address(address),
        .ram_datain(ram_datain),
        .ram_dataout(ram_dataout),
        .fifo_wren(fifo_wren),
        .fifo_rden(fifo_rden),
        .fifo_datain(fifo_datain),
        .fifo_dataout(fifo_dataout),
        .fifo_datacount(fifo_datacount)
    );

    // -------------------------------------------------------------------------
    // 3. SAAT SİNYALİ (CLOCK)
    // -------------------------------------------------------------------------
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 10ns periyot (100MHz)
    end

    // -------------------------------------------------------------------------
    // 4. TEST SENARYOSU
    // -------------------------------------------------------------------------
    initial begin
        // --- BAŞLANGIÇ AYARLARI ---
        $display("--------------------------------------------------");
        $display("--- SIMULASYON BASLIYOR: RAM FIFO FSM ORNEGI ---");
        $display("--------------------------------------------------");
        
        rst_n = 0;
        data_valid = 0;
        ram_rdy = 0;
        data_in = 0;
        address = 0;

        // Reset süresi
        #20;
        rst_n = 1;
        $display("[%0t] Reset birakildi. State: %s", $time, get_state_name(dut.current_state));
        @(posedge clk);

        // --- ADIM 1: FIFO'YA VERI YAZMA (IDLE -> RECEIVE) ---
        $display("\n--- ADIM 1: FIFO Dolduruluyor (5 Adet Veri) ---");
        
        // 1. Önce Valid'i çekip state'in değişmesini bekliyoruz (SENİN İSTEDİĞİN KISIM)
        data_valid = 1;
        $display("[%0t] Data Valid cekildi, State'in RECEIVE olmasi bekleniyor...", $time);
        
        @(posedge clk); // Bu clockta FSM: IDLE -> RECEIVE geçişi yapar.

        // 2. Şimdi verileri basıyoruz (Artık State RECEIVE olduğu için kaçırmaz)
        for (i = 0; i < 5; i++) begin
            data_in = 8'hA0 + i; // Örn: A0, A1, A2...
            
            // Veriyi hatta koyduk, bir clock bekle ki FSM bunu FIFO'ya yazsın
            @(posedge clk); 
            
            $display("[%0t] Veri Gonderildi: %h | State: %s | FIFO Count: %0d", 
                     $time, data_in, get_state_name(dut.current_state), fifo_datacount);
        end

        // 3. Veri biter bitmez valid'i düşürüyoruz
        data_valid = 0;
        data_in = 0; // Temizlik
        $display("[%0t] Veri Akisi Bitti, Valid 0 yapildi.", $time);
        
        @(posedge clk);
        $display("[%0t] Beklenen State: WAIT | Guncel: %s", $time, get_state_name(dut.current_state));

        // --- ADIM 2: RAM'E AKTARIM (WAIT -> WRITE_RAM) ---
        $display("\n--- ADIM 2: RAM Hazir Sinyali (ram_rdy) ve Yazma Islemi ---");
        
        // RAM yazmaya hazır diyelim
        ram_rdy = 1; 
        
        // FSM WRITE_RAM moduna geçip FIFO boşalana kadar bekleyecek.
        wait(dut.current_state == 3); // 3 = WRITE_RAM
        $display("[%0t] Yazma Basladi (State: WRITE_RAM).", $time);

        // FIFO boşalana kadar bekle (IDLE'a dönmesini bekle)
        wait(dut.current_state == 0); // 0 = IDLE
        ram_rdy = 0; // İşi bitti, sinyali çek

        $display("[%0t] Yazma Tamamlandi. State IDLE'a dondu.", $time);

        // --- ADIM 3: SONUÇLARI KONTROL ET ---
        $display("\n--- ADIM 3: RAM Icerik Kontrolu ---");
        $display("Testbench tarafindan yakalanan yazma islemleri (Shadow Memory):");
        
        for (i = 0; i < 5; i++) begin
            $display("Adres [%0d] -> Veri: %h", i, shadow_memory[i]);
        end

        $display("--------------------------------------------------");
        $display("--- TEST TAMAMLANDI ---");
        $display("--------------------------------------------------");
        $finish;
    end

    // -------------------------------------------------------------------------
    // 5. OTOMATİK ADRES YÖNETİMİ VE MONITOR
    // -------------------------------------------------------------------------
    
    always @(posedge clk) begin
        if (rst_n && ram_wren) begin
            $display("   >>> RAM WRITE DETECTED: Addr=%0d, Data=%h", address, ram_datain);
            shadow_memory[address] = ram_datain;
            address <= address + 1;
        end
        else if (dut.current_state == 0) begin // 0 = IDLE
            address <= 0;
        end
    end

    // Anlık durum takibi
    always @(dut.current_state) begin
        if (rst_n)
            $display("[MONITOR] State Degisti -> %s (Time: %0t)", get_state_name(dut.current_state), $time);
    end

endmodule