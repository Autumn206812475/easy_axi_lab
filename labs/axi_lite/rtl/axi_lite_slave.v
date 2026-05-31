// AXI4-Lite Slave - 16x32bit 寄存器，在 TODO 处填入实现

`timescale 1ns/1ps

module axi_lite_slave (
    input  wire        aclk,
    input  wire        aresetn,

    // AW
    input  wire        awvalid,
    output wire        awready,
    input  wire [31:0] awaddr,
    input  wire [2:0]  awprot,

    // W
    input  wire        wvalid,
    output wire        wready,
    input  wire [31:0] wdata,
    input  wire [3:0]  wstrb,

    // B
    output wire        bvalid,
    input  wire        bready,
    output wire [1:0]  bresp,

    // AR
    input  wire        arvalid,
    output wire        arready,
    input  wire [31:0] araddr,
    input  wire [2:0]  arprot,

    // R
    output wire        rvalid,
    input  wire        rready,
    output wire [31:0] rdata,
    output wire [1:0]  rresp
);

    reg [31:0] regs [0:15];
    reg [31:0]araddr_reg;
    reg [31:0]awaddr_reg;
    reg w_flag;
    reg flag;
    reg [3:0]wstrb_reg;
    reg [31:0]wdata_reg;
    integer i;
    reg aw_flag;//标记已经锁存了一笔写地址,控制aw_ready保证同一时间只处理一个写事务
    always @(posedge aclk or negedge aresetn) 
        if (!aresetn)
            flag <= 0;
        else if(w_flag && aw_flag)
            flag <= 1;
        else flag <= 0;
    reg [31:0]m;
    always @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            for (i = 0; i < 16; i = i + 1) regs[i] <= 32'h0;
            m <= 0;
            end 
        else if(flag)
            // TODO: AW + W 都握手后，按 wstrb 写入 regs[idx]
            
                for (i = 0; i < 4; i = i + 1) 
                    if(wstrb_reg[i])begin
                        regs[awaddr_reg[5:2]][i*8+:8] <= wdata_reg[i*8+:8];
                        m <= wdata_reg[i*8+:8];
                    end
        end
   

    // TODO 1 : AW 通道，awready 握手并锁存 awaddr
    
    
    assign awready = !aw_flag;
    always@(posedge aclk or negedge aresetn)
        if(!aresetn)
            aw_flag <= 0;
        else if(awready && awvalid)
            aw_flag <= 1;
        else if(bvalid && bready)   
            aw_flag <= 0;
    
    always@(posedge aclk or negedge aresetn)
        if(!aresetn)
            awaddr_reg <= 0;
        else if(awready && awvalid)
            awaddr_reg <= awaddr;


    // TODO 2 : W 通道，wready 握手并锁存 wdata 和 wstrb
    
    assign wready = !w_flag;
    
    
    always@(posedge aclk or negedge aresetn)
        if(!aresetn)
            w_flag <= 0;
        else if(wready && wvalid)
            w_flag <= 1;
        else if(bvalid && bready)   
            w_flag <= 0;
    always@(posedge aclk or negedge aresetn)
        if(!aresetn)begin
            wdata_reg <= 0;
            wstrb_reg <= 0;
        end
        else if(wready && wvalid)begin
            wdata_reg <= wdata;
            wstrb_reg <= wstrb;
        end
            
    // TODO 3 : 写提交 + B 通道
    reg bvalid_reg;
    assign bvalid = bvalid_reg;
    assign bresp  = 2'b00;
    always@(posedge aclk or negedge aresetn)
        if(!aresetn)
            bvalid_reg <= 0;
        else if(bvalid && bready)
            bvalid_reg <= 0;
        else if(w_flag && aw_flag)
            bvalid_reg <= 1;
        


    // TODO 4 : AR 通道，arready 握手并锁存 araddr
    reg ar_flag;
   
    assign arready = !ar_flag;
    always@(posedge aclk or negedge aresetn)
        if(!aresetn)
            ar_flag <= 0;
        else if(arready && arvalid)
            ar_flag <= 1;
        else if(rready && rvalid)
            ar_flag <= 0;

    always@(posedge aclk or negedge aresetn)
        if(!aresetn)
            araddr_reg <= 0;
        else if(arready && arvalid)
            araddr_reg <= araddr;
    // TODO 5 : R 通道
    reg rvalid_reg;
    assign rvalid = rvalid_reg;
    // always@(posedge aclk or negedge aresetn)
    //     if(!aresetn)
    //         rvalid_reg <= 0;
    //     else  
    //         rvalid_reg <= ar_flag;
    reg [31:0]rdata_reg;
    assign rdata  = rdata_reg;
    always@(posedge aclk or negedge aresetn)
        if(!aresetn)begin
            rdata_reg <= 0;
            rvalid_reg <= 0;
            end
        else if(ar_flag && !rvalid)begin
            rdata_reg <= regs[araddr_reg[5:2]];
            rvalid_reg <= 1;
        end
        else if(rvalid && rready)
            rvalid_reg <= 0;
    assign rresp  = 2'b00;

endmodule
