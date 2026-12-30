module adaptive_routing #(parameter COORD_WIDTH=2)(
    input [COORD_WIDTH-1:0] curr_x,curr_y,dest_x,dest_y,
    output reg [4:0] valid_ports
);
localparam NORTH=0,SOUTH=1,EAST=2,WEST=3,LOCAL=4;
always@(*) begin 
    valid_ports=5'b00000;
    if(dest_x==curr_x&&dest_y==curr_y) 
        valid_ports[4]=1;
    if(dest_x>curr_x)
        valid_ports[2]=1;
    if(dest_x<curr_x) 
        valid_ports[3]=1; 
    if(dest_y<curr_y)
        valid_ports[0]=1;
    if( dest_y>curr_y)
        valid_ports[1]=1;
end

endmodule
