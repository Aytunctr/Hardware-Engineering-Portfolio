module uart_rx (
    input logic CLK,
    input logic RST_N,
    input logic [15:0] CLK_DIV,
    input logic RX_LINE,
    output logic DONE,
    output logic [7:0] DATA_OUT
);
typedef enum logic {IDLE,RECEIVE} state_b;
state_b state;

logic [15:0] COUNTER; // SİSTEM SAATİ ÇOK HIZLI OLDUĞUDAN BU ARKADAŞ CLOCK GELDİKÇE SAYAR VE BÖYLECE , BELIRLENEN CLOCK_DIV İLE EŞİT OLDUĞUNDA BİR BİTLİK DATAYI YOLLAR.
logic [3:0] BITCOUNTER; //KAÇ BİT ATTIĞIMIZI TUTAR.
logic [7:0] RXBUFFER; //VERİMİZİ SAKLAMAMIZA YARAR.
always_ff @( posedge CLK or negedge RST_N ) begin : STATES
    if (!RST_N) begin
        state <= IDLE;
    end else begin
        case (state)
        IDLE: begin
            DONE <= 0;
            if (RX_LINE == 0) begin
                state <= RECEIVE;
                COUNTER <= 0;
                BITCOUNTER <= 0;
                RXBUFFER <= 0;
            end
        end
        RECEIVE: begin
            COUNTER <= COUNTER + 1;
            if (BITCOUNTER > 0 && CLK_DIV <= COUNTER) begin
                COUNTER <= 0;
                BITCOUNTER <= BITCOUNTER + 1;
                if (BITCOUNTER == 9) begin
                    state <= IDLE;
                    DONE <= 1;
                    DATA_OUT <= RXBUFFER;
                end
                else begin
                    RXBUFFER <= {RX_LINE, RXBUFFER[7:1]};
                end
            end
            else if (!BITCOUNTER && CLK_DIV / 2 <= COUNTER) begin
                BITCOUNTER <= BITCOUNTER + 1;
                COUNTER <= 0;
            end
        end 
        default: ;
    endcase
    end
    
end

endmodule