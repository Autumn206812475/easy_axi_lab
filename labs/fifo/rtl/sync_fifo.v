`timescale 1ns/1ps

module sync_fifo #(
    parameter DATA_WIDTH = 32,
    parameter DEPTH      = 8
) (
    input  wire                         clk                        ,
    input  wire                         rstn                       ,

    input  wire                         in_valid                   ,
    output wire                         in_ready                   ,
    input  wire          [DATA_WIDTH-1: 0]in_data                    ,

    output wire                          out_valid                  ,
    input  wire                         out_ready                  ,
    output wire          [DATA_WIDTH-1: 0]out_data                    
);

    localparam ADDR_W = (DEPTH <= 1) ? 1 : $clog2(DEPTH);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];//数据存储单元

    // TODO 1 : 读写指针，建议用 ADDR_W+1 位，最高位区分空满
    reg [ADDR_W:0]wr_ptr;
    reg [ADDR_W:0]rd_ptr;
    
    always @(posedge clk or negedge rstn) begin
        if(!rstn)
            wr_ptr <= 0;
        else if(in_valid && in_ready)begin
            if(wr_ptr == 7)begin
                wr_ptr[ADDR_W] <= ~wr_ptr[ADDR_W];
                wr_ptr[ADDR_W-1:0] <= 0;
            end
                
           // mem[wr_ptr] <= in_data;
            wr_ptr[ADDR_W-1:0] <= wr_ptr[ADDR_W-1:0] + 1;
        end 
    end

    always @(posedge clk or negedge rstn) begin
        if(!rstn)
            rd_ptr <= 0;
        else if(out_valid && out_ready)begin
            if(rd_ptr == 7)begin
                rd_ptr[ADDR_W] <= ~rd_ptr[ADDR_W];
                rd_ptr[ADDR_W-1:0] <= 0;
            end
                
           // out_data <= mem[rd_ptr];
            rd_ptr <= rd_ptr + 1;
        end 
    end


    // TODO 2 : empty / full
    wire empty;//读空
    wire full;//写满
    assign empty = (rd_ptr == wr_ptr);

    assign full = (wr_ptr[ADDR_W] != rd_ptr[ADDR_W]) && (wr_ptr[ADDR_W-1:0] == rd_ptr[ADDR_W-1:0]);



    // TODO 3 : 握手输出信号
    assign in_ready  = !full;
    
    assign out_data  = mem[rd_ptr[ADDR_W-1:0]];
    

    assign out_valid = ~empty;
    // TODO 4 : 时序逻辑，写握手存数据并更新读写指针
    integer i;
    always @(posedge clk) begin
        if (!rstn) begin
            for (i = 0; i < DEPTH; i = i + 1) 
                mem[i] <= {DATA_WIDTH{1'b0}};
        end 
        else if(in_valid && in_ready)begin
            mem[wr_ptr[ADDR_W-1:0]] <= in_data;
        end
    end
  
endmodule
