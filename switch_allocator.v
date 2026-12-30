module switch_allocator #(parameter PORTS=5,VCS=2)(
    input clk,rst,
    input [PORTS*VCS-1:0] switch_request,
    input [PORTS*VCS*3-1:0] allocated_port,
    input [PORTS*VCS-1:0] allocated_vc,credit_available,
    output reg [PORTS*VCS-1:0] switch_grant,
    output reg [PORTS*$clog2(PORTS*VCS)-1:0] switch_sel,
    output reg [PORTS-1:0] switch_valid
);
localparam TOTAL=PORTS*VCS,SEL_WIDTH=$clog2(TOTAL);
reg [TOTAL-1:0] eligible_req;
reg [PORTS*PORTS-1:0] output_req;
wire [TOTAL-1:0] input_grant;
wire [PORTS*PORTS-1:0] output_grant;
wire [PORTS-1:0] input_grant_valid,output_grant_valid;
integer i,j,k,p,q;
always@(*) begin
    eligible_req=0;
    for(i=0;i<TOTAL;i=i+1) begin
        if(switch_request[i]&&allocated_port[i*3+:3]<PORTS)
            eligible_req[i]=credit_available[allocated_port[i*3+:3]*VCS+allocated_vc[i]];
    end
end
genvar g;
generate
    for(g=0;g<PORTS;g=g+1) begin: ARB_GEN
        round_robin_arbiter #(VCS) input_arb(clk,rst,(|switch_grant[g*VCS+:VCS]),eligible_req[g*VCS+:VCS],input_grant[g*VCS+:VCS],input_grant_valid[g]);
        round_robin_arbiter #(PORTS) output_arb(clk,rst,1'b1,output_req[g*PORTS+:PORTS],output_grant[g*PORTS+:PORTS],output_grant_valid[g]);
    end
endgenerate
always@(*) begin
    output_req=0;
    for(j=0;j<PORTS;j=j+1) begin
        for(k=0;k<TOTAL;k=k+1) begin
            if(input_grant[k]&&input_grant_valid[k/VCS]&&allocated_port[k*3+:3]==j)
                output_req[j*PORTS+k/VCS]=1;
        end
    end
end
always@(*) begin
    switch_grant=0;
    switch_sel=0;
    switch_valid=0;
    for(p=0;p<PORTS;p=p+1) begin
        for(q=0;q<TOTAL;q=q+1) begin
            if(input_grant[q]&&input_grant_valid[q/VCS]&&allocated_port[q*3+:3]==p&&output_grant_valid[p]&&output_grant[p*PORTS+q/VCS]) begin
                switch_grant[q]=1;
                switch_sel[p*SEL_WIDTH+:SEL_WIDTH]=q;
                switch_valid[p]=1;
            end
        end
    end
end
endmodule