module vc_allocator #(parameter PORTS=5,VCS=2,DEPTH=4)(
    input clk,rst,
    input [PORTS*VCS-1:0] vc_request,
    input [PORTS*VCS*PORTS-1:0] valid_ports,
    input [PORTS*VCS*3-1:0] xy_port,
    input [PORTS*VCS*$clog2(DEPTH+1)-1:0] credit_count,
    input [PORTS*VCS-1:0] vc_release,
    output reg [PORTS*VCS-1:0] vc_grant,
    output reg [PORTS*VCS*3-1:0] granted_port,
    output reg [PORTS*VCS-1:0] granted_vc,vc_available
);
localparam TOTAL=PORTS*VCS,CW=$clog2(DEPTH+1);
wire [PORTS*3-1:0] selected_port;
wire [PORTS-1:0] select_valid,adaptive_available;
reg [TOTAL*TOTAL-1:0] arb_req;
wire [TOTAL*TOTAL-1:0] arb_grant;
wire [TOTAL-1:0] arb_grant_valid,arb_accept;
integer i,a,b,target;
genvar g,j;
generate
    for(g=0;g<PORTS;g=g+1) begin: CONGESTION_GEN
        assign adaptive_available[g]=vc_available[g*VCS+1]&&(credit_count[(g*VCS+1)*CW+:CW]!=0);
        congestion_selector #(DEPTH) cs(valid_ports[(g*VCS+1)*PORTS+:PORTS],adaptive_available,credit_count[1*CW+:CW],credit_count[3*CW+:CW],credit_count[5*CW+:CW],credit_count[7*CW+:CW],credit_count[9*CW+:CW],selected_port[g*3+:3],select_valid[g]);
    end
    for(j=0;j<TOTAL;j=j+1) begin: ARB_GEN
        round_robin_arbiter #(TOTAL) arb(clk,rst,arb_accept[j],arb_req[j*TOTAL+:TOTAL],arb_grant[j*TOTAL+:TOTAL],arb_grant_valid[j]);
        assign arb_accept[j]=arb_grant_valid[j]&&vc_available[j];
    end
endgenerate
always@(*) begin
    arb_req=0;
    target=0;
    for(i=0;i<TOTAL;i=i+1) begin
        if(vc_request[i]) begin
            target=-1;
            if((i%VCS)==1&&select_valid[i/VCS]&&selected_port[(i/VCS)*3+:3]<PORTS)
                target=selected_port[(i/VCS)*3+:3]*VCS+1;
            else if(xy_port[i*3+:3]<PORTS)
                target=xy_port[i*3+:3]*VCS;
            if(target>=0&&target<TOTAL) begin
                if(vc_available[target]&&credit_count[target*CW+:CW]!=0)
                    arb_req[target*TOTAL+i]=1;
            end
        end
    end
end
always@(*) begin
    vc_grant=0;
    granted_port=0;
    granted_vc=0;
    for(a=0;a<TOTAL;a=a+1) begin
        if(arb_accept[a]) begin
            for(b=0;b<TOTAL;b=b+1) begin
                if(arb_grant[a*TOTAL+b]) begin
                    vc_grant[b]=1;
                    granted_port[b*3+:3]=a/VCS;
                    granted_vc[b]=a%VCS;
                end
            end
        end
    end
end
always@(posedge clk or posedge rst) begin
    if(rst)
        vc_available<={TOTAL{1'b1}};
    else
        vc_available<=(vc_available|vc_release)&~arb_accept;
end
endmodule