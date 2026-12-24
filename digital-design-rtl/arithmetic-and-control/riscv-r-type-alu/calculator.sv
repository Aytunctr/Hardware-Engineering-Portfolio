module calculator #(
    parameter DATA_WIDTH = 32
) (
    input logic clk,
    input logic rst_n,
    input logic [DATA_WIDTH-1:0] data_in,
    output logic [DATA_WIDTH-1:0] data_out
);
    //INSTRUCTION MESSAGE
   logic [6:0]  opcode;
   logic [4:0]  rd;     
   logic [2:0]  funct3; 
   logic [4:0]  rs1;    
   logic [4:0]  rs2;    
   logic [6:0]  funct7;
   logic [31:0] i_buffer;
   //CONTROL FLAGS
   logic i_buffer_full;

    typedef enum logic [9:0] {
        ADD = 10'b0000000_000,
        SUB = 10'b0100000_000,
        AND = 10'b0000000_111,
        OR  = 10'b0000000_110,
        XOR = 10'b0000000_100,
        SLT = 10'b0000000_010

    } i_code;

   typedef enum logic [1:0] {IDLE,DECODING,OPERATION} states_b;
   states_b current_state , next_state;

   always_ff @( posedge clk or negedge rst_n ) begin
    if(!rst_n) begin
        current_state <= IDLE;
    end
    else begin 
        current_state <= next_state;
    end
   end
   always_comb begin
    if(!rst_n) begin
        
    end else begin
        case (current_state)
        IDLE: begin
            if(i_buffer_full) begin
            next_state = DECODING;
        end
        end
        DECODING: begin
            next_state = OPERATION;
        end
        OPERATION: begin
            next_state = IDLE;
        end
        default: next_state = IDLE;
    endcase
    end
   end
       always_ff @( posedge clk or negedge rst_n ) begin
        if(!rst_n) begin
            
        end else begin
            case(current_state) 
            IDLE: begin
                i_buffer = 0;            
                i_buffer = data_in;
                if(i_buffer != 0)begin
                    i_buffer_full = 1;
                end
            end
            DECODING: begin
                opcode = i_buffer[6:0];
                rd = i_buffer[11:7];
                funct3 = i_buffer[14:12];
                rs1 = i_buffer[19:15];
                rs2 = i_buffer[24:20];
                funct7 = i_buffer[31:25];
            end
            OPERATION: begin
                if(opcode == 7'b0110011) begin
                    case ({funct7,funct3})
                        ADD: begin
                            data_out = rs1 + rs2;
                        end
                        SUB: begin
                            data_out = rs1 - rs2;
                        end
                        AND: begin
                            data_out = rs1 & rs2;
                        end
                        OR: begin
                            data_out = rs1 | rs2;
                        end
                        XOR: begin
                            data_out = rs1 ^ rs2;
                        end
                        SLT: begin
                            data_out = (rs1 < rs2) ? 1 : 0;
                        end
                        default: ;

                    endcase
                end
            end 
            endcase
        end
    end
    
endmodule
