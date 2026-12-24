module twox1mux(
    input logic sel,
    input logic a , b,
    output logic y
);

always_comb begin
case(sel) 
1'b0: y = a;
1'b1: y = b;
default: y ='0;
endcase

end
endmodule