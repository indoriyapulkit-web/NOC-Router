module round_robin_arbiter #(parameter N=5)(
    input clk,rst,grant_accept,
    input [N-1:0] req,
    output reg [N-1:0] grant,
    output reg grant_valid
);
//north =0,south 1,,east=2,west =3,local=4;
reg [$clog2(N)-1:0] priority_ptr;
reg [$clog2(N)-1:0] winner_idx;
integer i,idx;
reg found;
always @(*) begin
    grant=0;
    grant_valid=0;
    winner_idx=0;
    found=0;
    for(i=0;i<N;i=i+1) begin
        idx=priority_ptr+i;
        if(idx>=N)
            idx=idx-N;
        if(req[idx]&&!found) begin
            grant=1'b1<<idx;
            grant_valid=1;
            winner_idx=idx;
            found=1;
        end
    end
end
always@(posedge clk or posedge rst ) begin 
    if(rst) begin 
        priority_ptr<=0;    
    end
    else begin 
        if(grant_valid&&grant_accept) begin 
            if(winner_idx==N-1)
                priority_ptr<=0;
            else
                priority_ptr<=winner_idx+1;
        end
    end
end
endmodule
