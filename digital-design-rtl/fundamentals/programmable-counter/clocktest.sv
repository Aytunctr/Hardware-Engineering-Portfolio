module clocktest (
  input logic clk,
  input logic rst,
  input logic [1:0] limit,
  output logic [1:0] s
  ); 
  always_ff@(posedge clk) begin
    if(s == limit || rst == 0) begin
      s <= 0;
    end
    else begin
    s <= s + 1;
    end
  end
    
endmodule