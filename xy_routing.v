module xy_routing #(parameter COORD_WIDTH=2)(
    input [COORD_WIDTH-1:0] curr_x,curr_y,dest_x,dest_y,
    output reg [2:0] out_port
);
localparam NORTH=3'd0,SOUTH=3'd1,EAST=3'd2,WEST=3'd3,LOCAL=3'd4;
always@(*)begin 
    if(dest_x==curr_x&&dest_y==curr_y) 
        out_port=LOCAL;
    else if(dest_x>curr_x)
        out_port=EAST;
    else if(dest_x<curr_x) 
        out_port=WEST;
    else if(dest_y<curr_y)
        out_port=NORTH;
    else 
        out_port=SOUTH;
end
endmodule
