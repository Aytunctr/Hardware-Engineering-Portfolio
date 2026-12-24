module fifoexample #(
    parameter RAM_DEPTH = 16,
    parameter RAM_WIDTH = 8
) (
    input logic rst_n,
    input logic clk,
    input logic [RAM_WIDTH-1:0] datain,
    output logic [RAM_WIDTH-1:0] dataout,
    input logic wren,
    input logic rden,
    output logic full,
    output logic empty
);
logic [RAM_WIDTH-1:0] ram [0:RAM_DEPTH-1];
logic [$clog2(RAM_DEPTH)-1:0] rdptr,wrptr;
output logic [$clog2(RAM_DEPTH):0] datacount;
always_ff @(posedge clk or negedge rst_n) begin : WriteRead
    if (rst_n == 0) begin
        rdptr <= '0;
        wrptr <= '0;
        datacount <= '0;
        dataout <= '0;
    end
    else begin
    case ({wren && !full , rden && !empty})
    //00 NONE
    2'b00: ;
    //01 READ
    2'b01: begin
    dataout <= ram[rdptr];
    rdptr <= rdptr + 1;
    datacount <= datacount - 1;
    if(rdptr == RAM_DEPTH - 1) begin rdptr <= 0; end 
    end
    //10 WRİTE
    2'b10: begin
    ram[wrptr] <= datain;
    wrptr <= wrptr + 1;
    datacount <= datacount + 1;
    if(wrptr == RAM_DEPTH - 1) begin wrptr <= 0; end 
    end
    //11 READ , WRITE
    2'b11: begin
    dataout <= ram[rdptr];
    rdptr <= rdptr + 1;
    ram[wrptr] <= datain;
    wrptr <= wrptr + 1;
    datacount <= datacount;
    if(rdptr == RAM_DEPTH - 1) begin rdptr <= 0; end 
    if(wrptr == RAM_DEPTH - 1) begin wrptr <= 0; end 
    end
    default: ;
    endcase
    end
end
    assign full = (datacount == RAM_DEPTH);
    assign empty = (datacount == 0);
endmodule