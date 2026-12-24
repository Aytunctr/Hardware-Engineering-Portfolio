module ramexample #(
parameter RAM_WIDHT = 16,
parameter RAM_DEPTH = 1024
)
(
input logic clk,
input logic wr_en,
input logic rd_en,
input logic [$clog2(RAM_DEPTH)-1:0] address,
input logic [RAM_WIDHT-1:0] data_in,
output logic [RAM_WIDHT-1:0] data_out
);
logic [RAM_WIDHT-1:0] ram [0:RAM_DEPTH-1];
always_ff @(posedge clk) begin
    if (wr_en) begin
        ram[address] <= data_in;
    end
    else if(rd_en) begin
         data_out <= ram[address];
    end
end
endmodule