module fsmexample (
    input  logic clk,
    input  logic rst_n,         
    output logic [4:0] counter
);

    typedef enum logic [1:0] {S0, S1, S2} state_b;
    state_b state;

    // 1. BLOK: State Geçişleri
    always_ff @(posedge clk or negedge rst_n) begin : states
        if (!rst_n) begin
            state <= S0;
        end else begin
            case (state)
                S0: if(counter == 29) state <= S1;
                S1: if(counter == 4) state <= S2;
                S2: if(counter == 24) state <= S0; 
                default:           state <= S0;
            endcase
        end
    end

    // 2. BLOK: Zamanlayıcı ve Kontrol Sinyali
    always_ff @(posedge clk or negedge rst_n) begin : counter_check
        if (!rst_n) begin
            counter <= 0;
        end else begin
            counter <= counter + 1;
            
        
            if (state == S0) begin
                if (counter == 29) begin
                    counter <= 0;
                end
            end
            else if (state == S1) begin
                if (counter == 4) begin
                    counter <= 0;
                end
            end
            else if (state == S2) begin 
                if (counter == 24) begin
                    counter <= 0;
                end
            end
        end
    end

endmodule