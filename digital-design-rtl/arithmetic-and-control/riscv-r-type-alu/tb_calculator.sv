`timescale 1ns / 1ps

module tb_calculator;

    // 1. Parametreler ve Sinyaller
    parameter DATA_WIDTH = 32;

    logic clk;
    logic rst_n;
    logic [DATA_WIDTH-1:0] data_in;
    logic [DATA_WIDTH-1:0] data_out;

    // 2. Modülü Çağırma (DUT: Device Under Test)
    calculator #(
        .DATA_WIDTH(DATA_WIDTH)
    ) u_dut (
        .clk(clk),
        .rst_n(rst_n),
        .data_in(data_in),
        .data_out(data_out)
    );

    // 3. Clock Oluşturma (10ns Periyot = 100MHz)
    always #5 clk = ~clk;

    // 4. Test Görevi (Task): Instruction Paketleyici
    // Bu task, senin rs1 ve rs2 değerlerini alıp RISC-V formatına sokar.
    task send_op(
        input [6:0] f7,      // Funct7
        input [2:0] f3,      // Funct3
        input [4:0] val1,    // RS1 Değeri (0-31 arası)
        input [4:0] val2,    // RS2 Değeri (0-31 arası)
        input [31:0] exp,    // Beklenen Sonuç
        input string name    // İşlem İsmi (ADD, SUB vs.)
    );
        begin
            // Instruction Paketleme (RISC-V Formatı)
            // [Funct7] [RS2] [RS1] [Funct3] [RD=0] [Opcode=0110011]
            data_in = {f7, val2, val1, f3, 5'd0, 7'b0110011};
            
            // FSM'in IDLE -> DECODING -> OPERATION geçişi için bekle
            @(posedge clk); // IDLE (Data alınır)
            @(posedge clk); // DECODING
            @(posedge clk); // OPERATION (Sonuç çıkar)
            
            // Sonucu Kontrol Et (Output bir cycle gecikmeli oturabilir, 1ns bekleyelim)
            #1; 
            
            if (data_out === exp) begin
                $display("| %7t | %-5s | %3d | %3d | %3d | %3d | PASS   |", 
                         $time, name, val1, val2, exp, data_out);
            end else begin
                $display("| %7t | %-5s | %3d | %3d | %3d | %3d | FAIL X |", 
                         $time, name, val1, val2, exp, data_out);
            end
            
            // Bir sonraki komut için data_in'i sıfırla ve IDLE'a dönüşü bekle
            @(posedge clk); 
            data_in = 0;
            @(posedge clk); // IDLE'a tam dönüş için güvenlik payı
        end
    endtask

    // 5. Test Senaryosu (Main Stimulus)
    initial begin
        // GTKWave Dosyası Oluştur
        $dumpfile("calculator.vcd");
        $dumpvars(0, tb_calculator);

        // Başlangıç Ayarları
        clk = 0;
        rst_n = 0;
        data_in = 0;

        // Reset At
        #20 rst_n = 1;
        #10;

        // Konsol Başlığı
        $display("------------------------------------------------------------------");
        $display("|   TIME  |  OP   | RS1 | RS2 | EXP | ACT | STATUS |");
        $display("------------------------------------------------------------------");

        // --- TESTLER ---
        // Format: send_op(funct7, funct3, rs1, rs2, beklenen_sonuc, "isim")
        
        // 1. ADD Testi (10 + 5 = 15)
        // funct7=0000000, funct3=000
        send_op(7'b0000000, 3'b000, 5'd10, 5'd5, 32'd15, "ADD");

        // 2. SUB Testi (20 - 8 = 12)
        // funct7=0100000, funct3=000
        send_op(7'b0100000, 3'b000, 5'd20, 5'd8, 32'd12, "SUB");

        // 3. AND Testi (7 & 3 -> 0111 & 0011 = 0011 -> 3)
        // funct7=0000000, funct3=111
        send_op(7'b0000000, 3'b111, 5'd7, 5'd3, 32'd3, "AND");

        // 4. OR Testi (4 | 1 -> 0100 | 0001 = 0101 -> 5)
        // funct7=0000000, funct3=110
        send_op(7'b0000000, 3'b110, 5'd4, 5'd1, 32'd5, "OR");

        // 5. XOR Testi (12 ^ 12 = 0)
        // funct7=0000000, funct3=100
        send_op(7'b0000000, 3'b100, 5'd12, 5'd12, 32'd0, "XOR");

        // 6. SLT Testi (2 < 10 -> Doğru -> 1)
        // funct7=0000000, funct3=010
        send_op(7'b0000000, 3'b010, 5'd2, 5'd10, 32'd1, "SLT");
        
         // 7. SLT Testi (15 < 5 -> Yanlış -> 0)
        send_op(7'b0000000, 3'b010, 5'd15, 5'd5, 32'd0, "SLT-F");

        $display("------------------------------------------------------------------");
        $display("TEST TAMAMLANDI. 'calculator.vcd' dosyasi olusturuldu.");
        $finish;
    end

endmodule