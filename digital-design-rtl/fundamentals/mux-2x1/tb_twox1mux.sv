`timescale 1ns / 1ps

module twox1mux_tb();

    // 1. Sinyal Tanimlamalari
    logic sel_tb;
    logic a_tb, b_tb;
    logic y_tb;

    // 2. DUT (Device Under Test) Baglantisi
    twox1mux DUT (
        .sel(sel_tb),
        .a(a_tb),
        .b(b_tb),
        .y(y_tb)
    );

    // 3. VCD Dosyasi Olusturma (GTKWave Icin)
    initial begin
        $dumpfile("mux_test.vcd");
        $dumpvars(0, twox1mux_tb);
    end

    // 4. Test Senaryosu
    initial begin
        $display("Zaman | sel | a | b | y");
        $display("-----------------------");
        $monitor("%5t |  %b  | %b | %b | %b", $time, sel_tb, a_tb, b_tb, y_tb);

        // Test 1: sel = 0 iken 'a' sinyali yansimali
        sel_tb = 1'b0; a_tb = 1'b0; b_tb = 1'b1; #10;
        sel_tb = 1'b0; a_tb = 1'b1; b_tb = 1'b0; #10;

        // Test 2: sel = 1 iken 'b' sinyali yansimali
        sel_tb = 1'b1; a_tb = 1'b1; b_tb = 1'b0; #10;
        sel_tb = 1'b1; a_tb = 1'b0; b_tb = 1'b1; #10;

        // Test 3: Rastgele Degisim
        sel_tb = 1'b0; a_tb = 1'b1; b_tb = 1'b1; #10;
        sel_tb = 1'b1; a_tb = 1'b1; b_tb = 1'b1; #10;

        $display("--- Test Tamamlandi ---");
        $finish;
    end

endmodule