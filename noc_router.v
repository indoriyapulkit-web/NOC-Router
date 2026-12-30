module noc_router #(parameter DATA_WIDTH=32,DEPTH=4,COORD_WIDTH=2)(
    input clk,rst,
    input [COORD_WIDTH-1:0] curr_x,curr_y,
    input [5*DATA_WIDTH-1:0] flit_in,
    input [4:0] valid_in,vc_id_in,
    input [9:0] credit_in,vc_release_in,
    output [5*DATA_WIDTH-1:0] flit_out,
    output [4:0] valid_out,vc_id_out,
    output [9:0] credit_out,vc_release_out
);
localparam PORTS=5,VCS=2,TOTAL=PORTS*VCS;
localparam CW=$clog2(DEPTH+1),SEL_WIDTH=$clog2(TOTAL);
wire [TOTAL-1:0] vc_request,vc_grant,switch_request,switch_grant;
wire [TOTAL*3-1:0] granted_port,allocated_port,xy_port;
wire [TOTAL-1:0] granted_vc,allocated_vc,vc_available;
wire [TOTAL*PORTS-1:0] valid_ports;
wire [TOTAL*DATA_WIDTH-1:0] input_flit_out;
wire [TOTAL*CW-1:0] credit_count;
wire [TOTAL-1:0] credit_available;
wire [PORTS*SEL_WIDTH-1:0] switch_sel;
wire [PORTS-1:0] switch_valid;
wire [PORTS*DATA_WIDTH-1:0] crossbar_flit_out;
wire [PORTS-1:0] crossbar_valid_out,crossbar_vc_id_out;
genvar i;
generate
    for(i=0;i<PORTS;i=i+1) begin: PORT_GEN
        input_port #(DATA_WIDTH,DEPTH,COORD_WIDTH) ip(clk,rst,curr_x,curr_y,flit_in[i*DATA_WIDTH+:DATA_WIDTH],valid_in[i],vc_id_in[i],vc_grant[i*VCS+:VCS],granted_port[i*VCS*3+:VCS*3],granted_vc[i*VCS+:VCS],switch_grant[i*VCS+:VCS],vc_request[i*VCS+:VCS],switch_request[i*VCS+:VCS],allocated_port[i*VCS*3+:VCS*3],allocated_vc[i*VCS+:VCS],valid_ports[i*VCS*PORTS+:VCS*PORTS],xy_port[i*VCS*3+:VCS*3],input_flit_out[i*VCS*DATA_WIDTH+:VCS*DATA_WIDTH],credit_out[i*VCS+:VCS],vc_release_out[i*VCS+:VCS]);
        output_port #(DATA_WIDTH,DEPTH) op(clk,rst,crossbar_flit_out[i*DATA_WIDTH+:DATA_WIDTH],crossbar_valid_out[i],crossbar_vc_id_out[i],credit_in[i*VCS+:VCS],flit_out[i*DATA_WIDTH+:DATA_WIDTH],valid_out[i],vc_id_out[i],credit_count[i*VCS*CW+:VCS*CW],credit_available[i*VCS+:VCS]);
    end
endgenerate
vc_allocator #(PORTS,VCS,DEPTH) va(clk,rst,vc_request,valid_ports,xy_port,credit_count,vc_release_in,vc_grant,granted_port,granted_vc,vc_available);
switch_allocator #(PORTS,VCS) sa(clk,rst,switch_request,allocated_port,allocated_vc,credit_available,switch_grant,switch_sel,switch_valid);
crossbar_switch #(PORTS,VCS,DATA_WIDTH) cs(input_flit_out,switch_sel,switch_valid,allocated_vc,crossbar_flit_out,crossbar_valid_out,crossbar_vc_id_out);
endmodule