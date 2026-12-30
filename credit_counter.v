module credit_counter #(parameter DEPTH=4)(
    input clk,rst,flit_sent,credit_return,
    output reg [$clog2(DEPTH+1)-1:0] credit_count,
    output credit_available
);
assign credit_available=(credit_count!=0);
always @(posedge clk or posedge rst) begin
    if(rst)
        credit_count<=DEPTH;
    else begin
        if(flit_sent&&!credit_return) begin
            if(credit_count>0)
                credit_count<=credit_count-1;
        end
        else if(!flit_sent&&credit_return) begin
            if(credit_count<DEPTH)
                credit_count<=credit_count+1;
        end
    end
end
endmodule