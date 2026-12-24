module zeroto15counter (
    input logic clk,
    input logic nrst,
    output logic [3:0] out
);
always_ff @(posedge clk or negedge nrst) begin 
if(nrst == 0) begin
    out <= 0;
end
else if (out == 15) begin
out <= 0;
end
else begin
    out <= out +1;
end

end

endmodule