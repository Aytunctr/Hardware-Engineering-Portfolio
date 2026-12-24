module uart_tx (
    input logic CLK,
    input logic RST_N,
    input logic [15:0] CLK_DIV,
    input logic [7:0] DATA_IN,
    input logic TX_EN,
    output logic DONE,
    output logic TX_LINE
);
typedef enum logic {IDLE,TRANSMIT} state_b;
state_b state;

logic [15:0] COUNTER; // SİSTEM SAATİ ÇOK HIZLI OLDUĞUDAN BU ARKADAŞ CLOCK GELDİKÇE SAYAR VE BÖYLECE , BELIRLENEN CLOCK_DIV İLE EŞİT OLDUĞUNDA BİR BİTLİK DATAYI YOLLAR.
logic [3:0] BITCOUNTER; //KAÇ BİT ATTIĞIMIZI TUTAR.
logic [9:0] TXBUFFER; //VERİMİZİ SAKLAMAMIZA YARAR.
always_ff @( posedge CLK or negedge RST_N ) begin : STATES
    if (!RST_N) begin
        state <= IDLE;
    end else begin
        case (state)
        IDLE: begin
            TX_LINE <= 1;
            DONE <= 0;
            if(TX_EN) begin
                state <= TRANSMIT;
                COUNTER <= 0;
                BITCOUNTER <= 0;
                TXBUFFER <= {1'b1,DATA_IN,1'b0};
            end
        end
        TRANSMIT: begin
            COUNTER <= COUNTER + 1;
            TX_LINE <= TXBUFFER[0];
            if(COUNTER == CLK_DIV) begin
                TXBUFFER <= TXBUFFER >> 1;
                COUNTER <= 0;
                BITCOUNTER <= BITCOUNTER + 1;
                if(BITCOUNTER == 9) begin
                state <= IDLE;
                DONE <= 1;
                end
            end 
        end 
        default: ;
    endcase
    end
    
end

endmodule