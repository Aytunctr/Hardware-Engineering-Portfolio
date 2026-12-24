`timescale 1ns/1ps

module tb_zeroto15counter;

    // DUT sinyalleri
    logic clk;
    logic nrst;
    logic [3:0] out;

    // DUT instance
    zeroto15counter dut (
        .clk (clk),
        .nrst(nrst),
        .out (out)
    );

    // ======================
    // Clock generation (10ns)
    // ======================
    always #5 clk = ~clk;

    // ======================
    // Test senaryosu
    // ======================
    initial begin
        // Init
        clk  = 0;
        nrst = 0;

        // Reset aktif
        #20;
        nrst = 1;   // reset bırak

        // Bir süre saymasını izle
        #200;

        // Reset'i tekrar dene (asenkron test)
        nrst = 0;
        #15;
        nrst = 1;

        #100;

        $display("TEST BITTI 🚀");
        $finish;
    end

    // ======================
    // Monitor
    // ======================
    initial begin
        $monitor("t=%0t | nrst=%b | out=%0d",
                 $time, nrst, out);
    end

endmodule
