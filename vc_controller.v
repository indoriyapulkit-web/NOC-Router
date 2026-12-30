module vc_controller(
    input clk,rst,
    input fifo_empty,
    input [1:0] flit_type,
    input vc_grant,
    input [2:0] granted_port,
    input granted_vc,
    input switch_grant,
    output reg vc_request,switch_request,
    output reg [2:0] allocated_port,
    output reg allocated_vc,
    output reg rd_en
);
localparam HEAD=2'b00,BODY=2'b01,TAIL=2'b10,HEAD_TAIL=2'b11;
localparam IDLE=2'd0,VC_ALLOC=2'd1,ACTIVE=2'd2;
reg [1:0] state,next_state;
always@(posedge clk or posedge rst ) begin 
    if(rst) begin 
        state<=0;
        allocated_port<=0;
        allocated_vc<=0;      
    end
    else begin
        state<=next_state; 
        if(state==VC_ALLOC&&vc_grant) begin
            allocated_port<=granted_port;
            allocated_vc<=granted_vc;
        end  
    end
end
always@(*)begin 
    next_state=state;
    case(state)
        IDLE:begin 
            if(!fifo_empty&&(flit_type==HEAD||flit_type==HEAD_TAIL)) begin
                next_state=VC_ALLOC;
            end
        end
        VC_ALLOC:begin 
            if(vc_grant) next_state=ACTIVE;
        end
        ACTIVE:begin 
            if(!fifo_empty&&switch_grant&&(flit_type==TAIL||flit_type==HEAD_TAIL)) 
                next_state=IDLE;   
        end
    endcase
end
always@(*) begin 
    vc_request=0;
    switch_request=0;
    rd_en=0;
    case(state) 
        VC_ALLOC:begin 
            vc_request=1;
        end 
        ACTIVE:begin 
            switch_request=!fifo_empty;
            rd_en=!fifo_empty&&switch_grant;
        end   
    endcase
end
endmodule
