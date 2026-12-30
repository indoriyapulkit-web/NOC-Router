module mesh_top #(parameter ROWS=4,COLS=4,DATA_WIDTH=32,DEPTH=4,COORD_WIDTH=2)(
    input clk,rst,
    input [ROWS*COLS*DATA_WIDTH-1:0] local_flit_in,
    input [ROWS*COLS-1:0] local_valid_in,local_vc_id_in,
    input [ROWS*COLS*2-1:0] local_credit_in,local_vc_release_in,
    output [ROWS*COLS*DATA_WIDTH-1:0] local_flit_out,
    output [ROWS*COLS-1:0] local_valid_out,local_vc_id_out,
    output [ROWS*COLS*2-1:0] local_credit_out,local_vc_release_out
);
localparam NORTH=0,SOUTH=1,EAST=2,WEST=3,LOCAL=4;
localparam [DATA_WIDTH-1:0] ZERO_FLIT=0;
wire [4*DATA_WIDTH-1:0] flit [0:ROWS-1][0:COLS-1];
wire [3:0] valid [0:ROWS-1][0:COLS-1],vc_id [0:ROWS-1][0:COLS-1];
wire [7:0] credit [0:ROWS-1][0:COLS-1],vc_release [0:ROWS-1][0:COLS-1];
genvar x,y;
generate
    for(y=0;y<ROWS;y=y+1) begin: ROW_GEN
        for(x=0;x<COLS;x=x+1) begin: COL_GEN
            localparam ID=y*COLS+x;
            localparam [COORD_WIDTH-1:0] CURR_X=x,CURR_Y=y;

            if(x==0&&y==0) begin
                noc_router #(DATA_WIDTH,DEPTH,COORD_WIDTH) router(clk,rst,CURR_X,CURR_Y,{local_flit_in[ID*DATA_WIDTH+:DATA_WIDTH],ZERO_FLIT,flit[y][x+1][WEST*DATA_WIDTH+:DATA_WIDTH],flit[y+1][x][NORTH*DATA_WIDTH+:DATA_WIDTH],ZERO_FLIT},{local_valid_in[ID],1'b0,valid[y][x+1][WEST],valid[y+1][x][NORTH],1'b0},{local_vc_id_in[ID],1'b0,vc_id[y][x+1][WEST],vc_id[y+1][x][NORTH],1'b0},{local_credit_in[ID*2+:2],2'b00,credit[y][x+1][WEST*2+:2],credit[y+1][x][NORTH*2+:2],2'b00},{local_vc_release_in[ID*2+:2],2'b00,vc_release[y][x+1][WEST*2+:2],vc_release[y+1][x][NORTH*2+:2],2'b00},{local_flit_out[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x]},{local_valid_out[ID],valid[y][x]},{local_vc_id_out[ID],vc_id[y][x]},{local_credit_out[ID*2+:2],credit[y][x]},{local_vc_release_out[ID*2+:2],vc_release[y][x]});
            end
            else if(x==COLS-1&&y==ROWS-1) begin
                noc_router #(DATA_WIDTH,DEPTH,COORD_WIDTH) router(clk,rst,CURR_X,CURR_Y,{local_flit_in[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x-1][EAST*DATA_WIDTH+:DATA_WIDTH],ZERO_FLIT,ZERO_FLIT,flit[y-1][x][SOUTH*DATA_WIDTH+:DATA_WIDTH]},{local_valid_in[ID],valid[y][x-1][EAST],1'b0,1'b0,valid[y-1][x][SOUTH]},{local_vc_id_in[ID],vc_id[y][x-1][EAST],1'b0,1'b0,vc_id[y-1][x][SOUTH]},{local_credit_in[ID*2+:2],credit[y][x-1][EAST*2+:2],2'b00,2'b00,credit[y-1][x][SOUTH*2+:2]},{local_vc_release_in[ID*2+:2],vc_release[y][x-1][EAST*2+:2],2'b00,2'b00,vc_release[y-1][x][SOUTH*2+:2]},{local_flit_out[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x]},{local_valid_out[ID],valid[y][x]},{local_vc_id_out[ID],vc_id[y][x]},{local_credit_out[ID*2+:2],credit[y][x]},{local_vc_release_out[ID*2+:2],vc_release[y][x]});
            end
            else if(x==0&&y==ROWS-1) begin
                noc_router #(DATA_WIDTH,DEPTH,COORD_WIDTH) router(clk,rst,CURR_X,CURR_Y,{local_flit_in[ID*DATA_WIDTH+:DATA_WIDTH],ZERO_FLIT,flit[y][x+1][WEST*DATA_WIDTH+:DATA_WIDTH],ZERO_FLIT,flit[y-1][x][SOUTH*DATA_WIDTH+:DATA_WIDTH]},{local_valid_in[ID],1'b0,valid[y][x+1][WEST],1'b0,valid[y-1][x][SOUTH]},{local_vc_id_in[ID],1'b0,vc_id[y][x+1][WEST],1'b0,vc_id[y-1][x][SOUTH]},{local_credit_in[ID*2+:2],2'b00,credit[y][x+1][WEST*2+:2],2'b00,credit[y-1][x][SOUTH*2+:2]},{local_vc_release_in[ID*2+:2],2'b00,vc_release[y][x+1][WEST*2+:2],2'b00,vc_release[y-1][x][SOUTH*2+:2]},{local_flit_out[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x]},{local_valid_out[ID],valid[y][x]},{local_vc_id_out[ID],vc_id[y][x]},{local_credit_out[ID*2+:2],credit[y][x]},{local_vc_release_out[ID*2+:2],vc_release[y][x]});
            end
            else if(x==COLS-1&&y==0) begin
                noc_router #(DATA_WIDTH,DEPTH,COORD_WIDTH) router(clk,rst,CURR_X,CURR_Y,{local_flit_in[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x-1][EAST*DATA_WIDTH+:DATA_WIDTH],ZERO_FLIT,flit[y+1][x][NORTH*DATA_WIDTH+:DATA_WIDTH],ZERO_FLIT},{local_valid_in[ID],valid[y][x-1][EAST],1'b0,valid[y+1][x][NORTH],1'b0},{local_vc_id_in[ID],vc_id[y][x-1][EAST],1'b0,vc_id[y+1][x][NORTH],1'b0},{local_credit_in[ID*2+:2],credit[y][x-1][EAST*2+:2],2'b00,credit[y+1][x][NORTH*2+:2],2'b00},{local_vc_release_in[ID*2+:2],vc_release[y][x-1][EAST*2+:2],2'b00,vc_release[y+1][x][NORTH*2+:2],2'b00},{local_flit_out[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x]},{local_valid_out[ID],valid[y][x]},{local_vc_id_out[ID],vc_id[y][x]},{local_credit_out[ID*2+:2],credit[y][x]},{local_vc_release_out[ID*2+:2],vc_release[y][x]});
            end
            else if(x==0) begin
                noc_router #(DATA_WIDTH,DEPTH,COORD_WIDTH) router(clk,rst,CURR_X,CURR_Y,{local_flit_in[ID*DATA_WIDTH+:DATA_WIDTH],ZERO_FLIT,flit[y][x+1][WEST*DATA_WIDTH+:DATA_WIDTH],flit[y+1][x][NORTH*DATA_WIDTH+:DATA_WIDTH],flit[y-1][x][SOUTH*DATA_WIDTH+:DATA_WIDTH]},{local_valid_in[ID],1'b0,valid[y][x+1][WEST],valid[y+1][x][NORTH],valid[y-1][x][SOUTH]},{local_vc_id_in[ID],1'b0,vc_id[y][x+1][WEST],vc_id[y+1][x][NORTH],vc_id[y-1][x][SOUTH]},{local_credit_in[ID*2+:2],2'b00,credit[y][x+1][WEST*2+:2],credit[y+1][x][NORTH*2+:2],credit[y-1][x][SOUTH*2+:2]},{local_vc_release_in[ID*2+:2],2'b00,vc_release[y][x+1][WEST*2+:2],vc_release[y+1][x][NORTH*2+:2],vc_release[y-1][x][SOUTH*2+:2]},{local_flit_out[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x]},{local_valid_out[ID],valid[y][x]},{local_vc_id_out[ID],vc_id[y][x]},{local_credit_out[ID*2+:2],credit[y][x]},{local_vc_release_out[ID*2+:2],vc_release[y][x]});
            end
            else if(x==COLS-1) begin
                noc_router #(DATA_WIDTH,DEPTH,COORD_WIDTH) router(clk,rst,CURR_X,CURR_Y,{local_flit_in[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x-1][EAST*DATA_WIDTH+:DATA_WIDTH],ZERO_FLIT,flit[y+1][x][NORTH*DATA_WIDTH+:DATA_WIDTH],flit[y-1][x][SOUTH*DATA_WIDTH+:DATA_WIDTH]},{local_valid_in[ID],valid[y][x-1][EAST],1'b0,valid[y+1][x][NORTH],valid[y-1][x][SOUTH]},{local_vc_id_in[ID],vc_id[y][x-1][EAST],1'b0,vc_id[y+1][x][NORTH],vc_id[y-1][x][SOUTH]},{local_credit_in[ID*2+:2],credit[y][x-1][EAST*2+:2],2'b00,credit[y+1][x][NORTH*2+:2],credit[y-1][x][SOUTH*2+:2]},{local_vc_release_in[ID*2+:2],vc_release[y][x-1][EAST*2+:2],2'b00,vc_release[y+1][x][NORTH*2+:2],vc_release[y-1][x][SOUTH*2+:2]},{local_flit_out[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x]},{local_valid_out[ID],valid[y][x]},{local_vc_id_out[ID],vc_id[y][x]},{local_credit_out[ID*2+:2],credit[y][x]},{local_vc_release_out[ID*2+:2],vc_release[y][x]});
            end
            else if(y==ROWS-1) begin
                noc_router #(DATA_WIDTH,DEPTH,COORD_WIDTH) router(clk,rst,CURR_X,CURR_Y,{local_flit_in[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x-1][EAST*DATA_WIDTH+:DATA_WIDTH],flit[y][x+1][WEST*DATA_WIDTH+:DATA_WIDTH],ZERO_FLIT,flit[y-1][x][SOUTH*DATA_WIDTH+:DATA_WIDTH]},{local_valid_in[ID],valid[y][x-1][EAST],valid[y][x+1][WEST],1'b0,valid[y-1][x][SOUTH]},{local_vc_id_in[ID],vc_id[y][x-1][EAST],vc_id[y][x+1][WEST],1'b0,vc_id[y-1][x][SOUTH]},{local_credit_in[ID*2+:2],credit[y][x-1][EAST*2+:2],credit[y][x+1][WEST*2+:2],2'b00,credit[y-1][x][SOUTH*2+:2]},{local_vc_release_in[ID*2+:2],vc_release[y][x-1][EAST*2+:2],vc_release[y][x+1][WEST*2+:2],2'b00,vc_release[y-1][x][SOUTH*2+:2]},{local_flit_out[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x]},{local_valid_out[ID],valid[y][x]},{local_vc_id_out[ID],vc_id[y][x]},{local_credit_out[ID*2+:2],credit[y][x]},{local_vc_release_out[ID*2+:2],vc_release[y][x]});
            end
            else if(y==0) begin
                noc_router #(DATA_WIDTH,DEPTH,COORD_WIDTH) router(clk,rst,CURR_X,CURR_Y,{local_flit_in[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x-1][EAST*DATA_WIDTH+:DATA_WIDTH],flit[y][x+1][WEST*DATA_WIDTH+:DATA_WIDTH],flit[y+1][x][NORTH*DATA_WIDTH+:DATA_WIDTH],ZERO_FLIT},{local_valid_in[ID],valid[y][x-1][EAST],valid[y][x+1][WEST],valid[y+1][x][NORTH],1'b0},{local_vc_id_in[ID],vc_id[y][x-1][EAST],vc_id[y][x+1][WEST],vc_id[y+1][x][NORTH],1'b0},{local_credit_in[ID*2+:2],credit[y][x-1][EAST*2+:2],credit[y][x+1][WEST*2+:2],credit[y+1][x][NORTH*2+:2],2'b00},{local_vc_release_in[ID*2+:2],vc_release[y][x-1][EAST*2+:2],vc_release[y][x+1][WEST*2+:2],vc_release[y+1][x][NORTH*2+:2],2'b00},{local_flit_out[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x]},{local_valid_out[ID],valid[y][x]},{local_vc_id_out[ID],vc_id[y][x]},{local_credit_out[ID*2+:2],credit[y][x]},{local_vc_release_out[ID*2+:2],vc_release[y][x]});
            end
            else begin
                noc_router #(DATA_WIDTH,DEPTH,COORD_WIDTH) router(clk,rst,CURR_X,CURR_Y,{local_flit_in[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x-1][EAST*DATA_WIDTH+:DATA_WIDTH],flit[y][x+1][WEST*DATA_WIDTH+:DATA_WIDTH],flit[y+1][x][NORTH*DATA_WIDTH+:DATA_WIDTH],flit[y-1][x][SOUTH*DATA_WIDTH+:DATA_WIDTH]},{local_valid_in[ID],valid[y][x-1][EAST],valid[y][x+1][WEST],valid[y+1][x][NORTH],valid[y-1][x][SOUTH]},{local_vc_id_in[ID],vc_id[y][x-1][EAST],vc_id[y][x+1][WEST],vc_id[y+1][x][NORTH],vc_id[y-1][x][SOUTH]},{local_credit_in[ID*2+:2],credit[y][x-1][EAST*2+:2],credit[y][x+1][WEST*2+:2],credit[y+1][x][NORTH*2+:2],credit[y-1][x][SOUTH*2+:2]},{local_vc_release_in[ID*2+:2],vc_release[y][x-1][EAST*2+:2],vc_release[y][x+1][WEST*2+:2],vc_release[y+1][x][NORTH*2+:2],vc_release[y-1][x][SOUTH*2+:2]},{local_flit_out[ID*DATA_WIDTH+:DATA_WIDTH],flit[y][x]},{local_valid_out[ID],valid[y][x]},{local_vc_id_out[ID],vc_id[y][x]},{local_credit_out[ID*2+:2],credit[y][x]},{local_vc_release_out[ID*2+:2],vc_release[y][x]});
            end
        end
    end
endgenerate
endmodule