module axifsm  (
    //GLOBAL
    input logic CLK,
    input logic RST_N,
    //WRITE ADRESS
    input logic [7:0] s_axi_awaddr,
    input logic awvalid,
    output logic awready,
    //WRITE
    input logic [15:0] s_axi_wdata,
    input logic wvalid,
    output logic wready,
    //WRITE RESPONSE 
    output logic [1:0]  s_axi_bresp,
    output logic s_axi_bvalid,
    input  logic s_axi_bready,
    //READ ADRESS
    input  logic [7:0] s_axi_araddr,
    input  logic s_axi_arvalid,
    output logic s_axi_arready,
    //READ
    output logic [7:0] s_axi_rdata,
    output logic s_axi_rvalid,
    input  logic s_axi_rready,
    //UART HATLARI
    output logic TX_LINE,
    input logic RX_LINE

);
    logic [15:0] CLK_DIV;
    logic [7:0] tx_data_reg;
    logic [7:0] rx_data_reg;
    logic tx_en_sig;
    logic tx_done_sig;
    logic rx_done_sig;
    logic [15:0] uart_cpb_reg;
    logic [7:0] uart_stp_reg;
    logic [7:0] uart_rdr_reg;
    logic [7:0] uart_tdr_reg;
    logic [7:0] uart_cfg_reg;
    logic [7:0] axiadress;

uart_tx uart_tx_inst (
        .CLK(CLK),
        .RST_N(RST_N),
        .CLK_DIV(CLK_DIV),
        .DATA_IN(tx_data_reg),
        .TX_EN(tx_en_sig),
        .DONE(tx_done_sig),
        .TX_LINE(TX_LINE)
    );
uart_rx uart_rx_inst (
        .CLK(CLK),
        .RST_N(RST_N),
        .CLK_DIV(CLK_DIV),
        .RX_LINE(RX_LINE),
        .DONE(rx_done_sig),      
        .DATA_OUT(rx_data_reg) 
    );
typedef enum logic [3:0] {
UART_CPB = 0,
UART_STP = 4,
UART_RDR = 8,
UART_TDR = 12,
UART_CFG = 10
} uart_b;
uart_b uart;
typedef enum logic [2:0] {IDLE,ADRESS,OPERATION,TRANSPORTATION,RESPONSE} state_b;
state_b current_state , next_state;
always_ff @(posedge CLK) begin
    if(!RST_N) begin
        current_state <= IDLE;
    end else begin
        current_state <= next_state;
    end
    
end
always_comb begin
    if(tx_done_sig) begin
        uart_cfg_reg = 1;
    end
    else if(axiadress == UART_CFG && s_axi_rdata == 1) begin
        uart_cfg_reg = 0;
    end
    case (current_state)
        IDLE: begin
                if((awvalid && awready) || (s_axi_arready && s_axi_arvalid)) begin
                    next_state = ADRESS;
                end
            end 
        ADRESS: begin
                if((wvalid && wready) || (s_axi_rready && s_axi_rvalid)) begin
                    next_state = OPERATION;
                end 
            end
        OPERATION: begin
            next_state = TRANSPORTATION;
            end
        TRANSPORTATION: begin
            next_state = RESPONSE;
        end
        RESPONSE: begin
            if (s_axi_bvalid && s_axi_bready) begin
                    next_state = IDLE;
            end else if(!s_axi_bvalid) begin
                    next_state = IDLE;
            end
        end
        default: next_state = IDLE; 
    endcase
end
always_ff @(posedge CLK or negedge RST_N) begin
    if(!RST_N) begin
        awready <= 1;
        wready  <= 1;
        s_axi_arready <= 1;
        s_axi_rvalid <= 1;
        tx_en_sig <= 0;
        CLK_DIV <= 16'd417; 
        s_axi_rdata <= 0;
        uart_cpb_reg <= 0;
        uart_stp_reg <= 0;
        uart_rdr_reg <= 0;
        uart_tdr_reg <= 0;
    end else begin
    case (current_state)
        IDLE: begin
            tx_en_sig <= 0;
            awready <= 1;
            wready <= 1;
            s_axi_arready <= 1;
            s_axi_rvalid <= 1;
            s_axi_bvalid <= 0;
            s_axi_bresp <= 1;
        end 
        ADRESS: begin
            awready <= 0;
            s_axi_arready <= 0;
            if(s_axi_arvalid) begin
                axiadress <= s_axi_araddr;
            end
            else if(wvalid) begin
                axiadress <= s_axi_awaddr;
            end
        end
        OPERATION: begin
            awready <= 0;
            wready <= 0;
            s_axi_arready <= 0;
            s_axi_rvalid <= 0;
            case (axiadress)
                UART_CPB: begin //BAUD
                    uart_cpb_reg <= s_axi_wdata;
                end 
                UART_STP: begin //STOP BİT
                    uart_stp_reg <= s_axi_wdata;
                end
                UART_RDR: begin //OKUMA 
                    uart_rdr_reg <= rx_data_reg;
                end
                UART_TDR: begin //YAZMA
                    uart_tdr_reg <= s_axi_wdata;
                end
                UART_CFG: begin //STATE
                end
                default: ;
            endcase
        end
        TRANSPORTATION: begin
            awready <= 0;
            wready <= 0;
            case (axiadress)
                UART_CPB: begin
                    CLK_DIV <= uart_cpb_reg;
                    s_axi_bvalid <= 1;
                    s_axi_bresp <= 0;
                end 
                UART_STP: begin
                    s_axi_bvalid <= 1;
                    s_axi_bresp <= 0;
                end
                UART_RDR: begin
                    s_axi_rdata <= uart_rdr_reg;
                end
                UART_TDR: begin
                    tx_en_sig <= 1;
                    tx_data_reg <= uart_tdr_reg;
                    s_axi_bvalid <= 1;
                    s_axi_bresp <= 0;
                end
                UART_CFG: begin
                    s_axi_rdata <= uart_cfg_reg;
                end
            endcase
        end
        RESPONSE:;
        default:;
    endcase
    end
end
endmodule

