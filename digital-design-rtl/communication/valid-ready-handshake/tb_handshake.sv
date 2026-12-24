
`timescale 1ns / 1ps


module tb_handshake_platinum(); // İstersen adını tb_handshake_diamond yapabilirsin


// --- SİNYALLER ---

logic clk;

logic rst_n;

logic [7:0] data_in;

logic data_valid;


// Modül Çıkışları

logic data_ready;

logic dataout_valid;

logic dataout_ready;

logic [31:0] data_out;


// --- TEST AYARLARI ---

int PACKET_COUNT = 12500;

int error_count = 0;

int correct_packets = 0;


// UUT (Unit Under Test)

handshake uut (

.data_in(data_in),

.data_valid(data_valid),

.clk(clk),

.rst_n(rst_n),

.data_ready(data_ready),

.dataout_valid(dataout_valid),

.dataout_ready(dataout_ready),

.data_out(data_out)

);


// 100MHz Clock

always #5 clk = ~clk;


// ----------------------------------------------------------------

// ANA TEST SENARYOSU

// ----------------------------------------------------------------

initial begin

$dumpfile("handshake_platinum.vcd");

$dumpvars(0, tb_handshake_platinum);

// Başlangıç Durumu

clk = 0; rst_n = 0; data_valid = 0; data_in = 0;

// Reset

#50 rst_n = 1;

$display("\n=======================================================");

$display("💎 DIAMOND TEST: 0x00 DAHİL TAM YÜK 💎");

$display("Toplam Paket: %0d", PACKET_COUNT);

$display("UYARI: Design kodun 0 verisini desteklemiyorsa sistem donabilir!");

$display("=======================================================\n");


for (int i = 0; i < PACKET_COUNT; i++) begin

logic [7:0] b1, b2, b3, b4;

logic [31:0] expected_val;

logic [31:0] captured_val;


// --- DEĞİŞİKLİK BURADA ---

// Eskiden: do b1 = $random; while(b1 == 0); (0 gelmesin diye zorluyorduk)

// Şimdi: Direkt atıyoruz. 0 da gelebilir, 255 de.

b1 = $random;

b2 = $random;

b3 = $random;

b4 = $random;


// Sırasıyla Gönder

send_byte(b1);

send_byte(b2);

send_byte(b3);

send_byte(b4);


// 4. Byte gitti, modül işlesin diye 3 cycle bekle (Tam Senkron)

@(posedge clk);

@(posedge clk);

@(posedge clk);


// Kontrol Et

captured_val = data_out;

// Design Mantığı: Son gelen (b4) MSB'ye oturur.

expected_val = {b4, b3, b2, b1};


if (captured_val !== expected_val) begin

$display("❌ HATA [Paket %0d]: Beklenen %h, Gelen %h", i, expected_val, captured_val);

error_count++;

if (error_count > 10) $finish;

end else begin

correct_packets++;

end


if (i > 0 && i % 2500 == 0) $display("[%t] %0d Paket basariyla aktarildi...", $time, i);

end


$display("\n=======================================================");

if (error_count == 0) begin

$display("🏆 OPERASYON BAŞARILI! %0d Paket hatasız aktarıldı.", correct_packets);

$display("Sistem 0x00 edge-case verileriyle de hatasiz calisiyor.");

end else begin

$display("❌ TEST BAŞARISIZ! Hata Sayısı: %0d", error_count);

end

$display("=======================================================");

$finish;

end


// ----------------------------------------------------------------

// TASK: GÜVENLİ DATA GÖNDERME

// ----------------------------------------------------------------

task send_byte(input [7:0] val);

begin

data_in <= val;

data_valid <= 1;


// Karşı taraf "Hazırım" diyene kadar Valid'i 1'de tut (Israrcı Mod)

// Eğer design 0 alınca kilitlenirse, simülasyon burada sonsuza kadar döner (Deadlock).

do begin

@(posedge clk);

end while (data_ready == 0);

// Veri alındı, Valid'i çek

data_valid <= 0;

data_in <= 0;

end

endtask


endmodule 