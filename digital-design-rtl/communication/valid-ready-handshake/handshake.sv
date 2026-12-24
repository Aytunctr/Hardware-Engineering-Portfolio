module handshake (
    input logic [7:0] data_in,
    input logic data_valid,
    input logic clk,
    input logic rst_n,
    output logic data_ready,
    output logic dataout_valid,
    output logic dataout_ready,
    output logic [31:0] data_out

);
    logic [7:0] handshakebuffer;
    logic handshakefull;
    logic [31:0] packagebuffer;
    logic [2:0] datacounter = 0;
    always_ff @(posedge clk or negedge rst_n) begin : blockName
        if(!rst_n) begin
            handshakebuffer <= 0;
            packagebuffer <= 0;
            dataout_ready <= 0;
            dataout_valid <= 0;
            handshakefull <= 0;
        end else begin
            if(data_ready && data_valid) begin
            handshakebuffer <= data_in;
            handshakefull <= 1;
            dataout_valid <= 1;
        end
        if(datacounter < 4) begin
            dataout_ready <= 1;
            if(dataout_valid && dataout_ready) begin
            packagebuffer <= {handshakebuffer, packagebuffer[31:8]};
            handshakebuffer <= 0;
            handshakefull <= 0;
            dataout_valid <= 0;
            datacounter <= datacounter + 1;
            end
        end
        else begin
            datacounter <= 0;
            data_out <= packagebuffer;
            packagebuffer <= '0;
        end
        end
        
    end
    always_comb begin
        if(!handshakefull) begin
            data_ready = 1;
        end
        else begin
            data_ready = 0;
        end
    end

endmodule