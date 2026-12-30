module sync_fifo #(parameter DATA_WIDTH=32,DEPTH=4)(
    input clk,rst,wr_en,rd_en,
    input [DATA_WIDTH-1:0] data_in,
    output [DATA_WIDTH-1:0] data_out,
    output full,empty,
    output reg [$clog2(DEPTH+1)-1:0] count
);
reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
reg [$clog2(DEPTH)-1:0] wr_ptr,rd_ptr;
assign data_out=mem[rd_ptr];
assign full=(count==DEPTH) ;
assign empty=(count==0);
always@(posedge rst or posedge clk )begin
    if(rst) begin 
        wr_ptr<=0;
        rd_ptr<=0;
        count<=0;
    end 
    else begin 
        if(wr_en&&!full) begin 
            mem[wr_ptr]<=data_in;
            if(wr_ptr==DEPTH-1)
                wr_ptr<=0;
            else
                wr_ptr<=wr_ptr+1;
        end
        if(rd_en&&!empty) begin 
            if(rd_ptr==DEPTH-1)
                rd_ptr<=0;
            else
                rd_ptr<=rd_ptr+1;
        end
        case({wr_en&&!full,rd_en&&!empty})
            2'b10:count<=count+1;
            2'b01:count<=count-1;
            default: count<=count;
        endcase
        
    end
end
endmodule
