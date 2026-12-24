module uartfsmexample (
    input logic CLK,
    input logic RST_N,
    input logic RX_LINE,     
    output logic TX_LINE,     
    output logic [7:0] received_data,
    output logic LED1,
    output logic LED2
);
    logic rx_done_sig;        
    logic tx_done_sig;       
    logic [7:0] tx_data_reg;  
    logic tx_en_sig;          
    logic [15:0] clk_div_val = 16'd234;

    uart_rx uart_rx_inst (
        .CLK(CLK),
        .RST_N(RST_N),
        .CLK_DIV(clk_div_val),
        .RX_LINE(RX_LINE),
        .DONE(rx_done_sig),      
        .DATA_OUT(received_data) 
    );

    uart_tx uart_tx_inst (
        .CLK(CLK),
        .RST_N(RST_N),
        .CLK_DIV(clk_div_val),
        .DATA_IN(tx_data_reg),
        .TX_EN(tx_en_sig),
        .DONE(tx_done_sig),
        .TX_LINE(TX_LINE)
    );


    typedef enum {RECEIVE , ANALYSIS} state_b;
    state_b state;

    always_ff @( posedge CLK or negedge RST_N ) begin
        case (state)
            RECEIVE: begin
                LED1 <= 0;
                LED2 <= 0;
                tx_data_reg <= 0;
                if(rx_done_sig == 1) begin
                    state <= ANALYSIS;
                end
            end
            ANALYSIS: begin
                case (received_data)
                    8'h3: begin
                        LED1 <= 1;
                        state <= RECEIVE;
                    end
                    8'h4: begin
                        LED2 <= 1;
                        state <= RECEIVE;
                    end
                    8'h5: begin
                        tx_en_sig <= 1;
                        tx_data_reg <= {"O"};
                        state <= RECEIVE;
                    end
                    default: begin
                        LED1 <= 0;
                        LED2 <= 0;
                        state <= RECEIVE;
                    end
                endcase
            end
            default: ;
        endcase
    end  
endmodule