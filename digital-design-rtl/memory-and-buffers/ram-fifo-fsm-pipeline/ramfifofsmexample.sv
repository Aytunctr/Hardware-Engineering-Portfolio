module ramfifofsmexample #(
    parameter DATA_IN = 8,
    parameter RAM_WIDTH = 8,
    parameter RAM_DEPTH = 16,
    parameter FIFORAM_WIDTH = 8,
    parameter FIFORAM_DEPTH = 16
)   (
    input logic clk,
    input logic rst_n, 
    input logic data_valid,
    input logic ram_rdy,
    input logic [DATA_IN-1:0] data_in,
    output logic ram_wren,
    output logic ram_rden,
    input logic [$clog2(RAM_DEPTH)-1:0] address,
    output logic [RAM_WIDTH-1:0] ram_datain ,
    output logic [RAM_WIDTH-1:0] ram_dataout,
    output logic fifo_wren,
    output logic fifo_rden,
    output logic [RAM_WIDTH-1:0] fifo_datain ,
    output logic [RAM_WIDTH-1:0] fifo_dataout,
    output logic [$clog2(RAM_DEPTH):0] fifo_datacount
    );
    fifoexample #(
        .RAM_WIDTH(FIFORAM_WIDTH),
        .RAM_DEPTH(FIFORAM_DEPTH)
    )
    fifo_inst (
        .clk(clk),
        .rst_n(rst_n),
        .datain(fifo_datain),
        .dataout(fifo_dataout),
        .datacount(fifo_datacount),
        .wren(fifo_wren),
        .rden(fifo_rden),
        .full(fifo_full),
        .empty(fifo_empty)
    );
    ramexample #(
        .RAM_WIDHT(RAM_WIDTH),     // RAM veri genişliği
        .RAM_DEPTH(RAM_DEPTH)    // RAM derinliği
    ) ram_inst (
        .clk(clk),
        .wr_en(ram_wren),
        .rd_en(ram_rden),
        .address(address),
        .data_in(ram_datain),
        .data_out(ram_dataout)
    );

    logic fifo_full, fifo_empty;
    
    // STATES
    typedef enum logic [2:0] {IDLE, RECEIVE , CHECK , WAIT , WRITE_RAM} state_b;
    state_b current_state , next_state;
    
    always_ff @(posedge clk or negedge rst_n) begin : Sequential_Logic //İlerleme mantığı tanımladım
        if(!rst_n) begin
            current_state <= IDLE;
        end
        else begin
            current_state <= next_state;
        end
    end
    always_comb begin : Combinational_Logic //Şimdi ise , hangi durumda nereye gidileceğini tanımlıyorum.
        next_state = current_state;
        case (current_state)
            IDLE: begin
                if (data_valid && !fifo_full) begin
                    next_state = RECEIVE;
                end
            end
            RECEIVE: begin
                if(!data_valid) begin
                    next_state = WAIT;
                end
            end
            WAIT: begin
                 if(ram_rdy && !fifo_empty) begin
                    next_state = WRITE_RAM;
                end
            end
            WRITE_RAM: begin
                if(fifo_empty) begin
                    next_state = IDLE;
                end
            end
            default: begin
                next_state = IDLE;
            end
        endcase
    end
    always_comb begin : Combinational_Process
        if(!rst_n) begin
        ram_wren  = 0;
        ram_rden  = 0;
        fifo_wren = 0;
        fifo_rden = 0;
        end
        else begin
        ram_wren  = 0;
        ram_rden  = 0;
        fifo_wren = 0;
        fifo_rden = 0;
        case(current_state) 
        IDLE: begin
        ram_wren  = 0;
        ram_rden  = 0;
        fifo_wren = 0;
        fifo_rden = 0;
        end
        RECEIVE: begin
        fifo_wren = 1;
        fifo_datain = data_in;
        end
        WAIT: begin
        fifo_wren = 0;
        fifo_rden = 1;
        end
        WRITE_RAM: begin
        ram_wren = 1;
        fifo_rden = 1;
        ram_datain = fifo_dataout;
        end
        endcase
        end

    end

endmodule
