module input_port #(parameter DATA_WIDTH=32,DEPTH=4,COORD_WIDTH=2)(
    input clk,rst,
    input [COORD_WIDTH-1:0] curr_x,curr_y,
    input [DATA_WIDTH-1:0] flit_in,
    input valid_in,vc_id_in,
    input [1:0] vc_grant,
    input [5:0] granted_port,
    input [1:0] granted_vc,switch_grant,
    output [1:0] vc_request,switch_request,
    output [5:0] allocated_port,
    output [1:0] allocated_vc,
    output [9:0] valid_ports,
    output [5:0] xy_port,
    output [2*DATA_WIDTH-1:0] flit_out,
    output [1:0] credit_return,vc_release
);
localparam HEAD=2'b00,BODY=2'b01,TAIL=2'b10,HEAD_TAIL=2'b11;
wire [1:0] flit_type_es,flit_type_ad;
wire [COORD_WIDTH-1:0] dest_x_es,dest_y_es,dest_x_ad,dest_y_ad;
wire [DATA_WIDTH-1:0] fifo_data_es,fifo_data_ad;
wire fifo_wd_es,fifo_wd_ad,rd_en_fifo_es,rd_en_fifo_ad;
wire fifo_es_empty,fifo_es_full,fifo_ad_empty,fifo_ad_full;
wire [$clog2(DEPTH+1)-1:0] count_es,count_ad;

assign flit_out={fifo_data_ad,fifo_data_es};
assign flit_type_es=fifo_data_es[DATA_WIDTH-1-:2];
assign flit_type_ad=fifo_data_ad[DATA_WIDTH-1-:2];
assign dest_x_es=fifo_data_es[DATA_WIDTH-3-:COORD_WIDTH];
assign dest_y_es=fifo_data_es[DATA_WIDTH-3-COORD_WIDTH-:COORD_WIDTH];
assign dest_x_ad=fifo_data_ad[DATA_WIDTH-3-:COORD_WIDTH];
assign dest_y_ad=fifo_data_ad[DATA_WIDTH-3-COORD_WIDTH-:COORD_WIDTH];
assign fifo_wd_es=!rst&&valid_in&&!vc_id_in&&!fifo_es_full;
assign fifo_wd_ad=!rst&&valid_in&&vc_id_in&&!fifo_ad_full;
assign valid_ports[4:0]=5'b00000;

sync_fifo #(DATA_WIDTH,DEPTH) escape_fifo(clk,rst,fifo_wd_es,rd_en_fifo_es,flit_in,fifo_data_es,fifo_es_full,fifo_es_empty,count_es);

sync_fifo #(DATA_WIDTH,DEPTH) adaptive_fifo(clk,rst,fifo_wd_ad,rd_en_fifo_ad,flit_in,fifo_data_ad,fifo_ad_full,fifo_ad_empty,count_ad);

xy_routing #(COORD_WIDTH) xy_vc0(curr_x,curr_y,dest_x_es,dest_y_es,xy_port[2:0]);

xy_routing #(COORD_WIDTH) xy_vc1(curr_x,curr_y,dest_x_ad,dest_y_ad,xy_port[5:3]);

adaptive_routing #(COORD_WIDTH) ar(curr_x,curr_y,dest_x_ad,dest_y_ad,valid_ports[9:5]);

vc_controller vc_fifo_es(clk,rst,fifo_es_empty,flit_type_es,vc_grant[0],granted_port[2:0],granted_vc[0],switch_grant[0],vc_request[0],switch_request[0],allocated_port[2:0],allocated_vc[0],rd_en_fifo_es);

vc_controller vc_fifo_ad(clk,rst,fifo_ad_empty,flit_type_ad,vc_grant[1],granted_port[5:3],granted_vc[1],switch_grant[1],vc_request[1],switch_request[1],allocated_port[5:3],allocated_vc[1],rd_en_fifo_ad);

assign vc_release[0]=rd_en_fifo_es&&(flit_type_es==TAIL||flit_type_es==HEAD_TAIL);
assign vc_release[1]=rd_en_fifo_ad&&(flit_type_ad==TAIL||flit_type_ad==HEAD_TAIL);
assign credit_return[0]=rd_en_fifo_es;
assign credit_return[1]=rd_en_fifo_ad;
endmodule