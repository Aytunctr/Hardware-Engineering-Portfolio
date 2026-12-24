module rgbtraffic (
    input logic button,
    input logic RST_N,
    output logic redled,
    output logic yellowled,
    output logic greenled
);
    typedef enum logic [1:0] {RED,YELLOW,GREEN} state_b;
    state_b nextstate , currentstate;

    always_ff @(posedge button) begin : States
            currentstate <= nextstate;
    end
    always_comb begin : OPERATIONS
    if(!RST_N) begin
            redled = 0;
            greenled = 0;
            yellowled = 0;
    end else begin
        case (currentstate)
            RED: begin
                redled = 0;
                yellowled = 1;
                greenled = 1;
                nextstate = YELLOW;
            end
            YELLOW: begin
                yellowled = 0;
                redled = 1;
                greenled = 1;
                nextstate = GREEN;
            end
            GREEN: begin
                greenled = 0;
                yellowled = 1;
                redled = 1;
                nextstate = RED;
            end
            default:  ;
        endcase
    end
    end
endmodule