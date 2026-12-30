module congestion_selector #(parameter DEPTH=4)(
    input [4:0] valid_ports,vc_available,
    input [$clog2(DEPTH+1)-1:0] credit_north,credit_south,credit_east,credit_west,credit_local,
    output reg [2:0] selected_port,
    output reg select_valid
);
localparam NORTH=3'd0,SOUTH=3'd1,EAST=3'd2,WEST=3'd3,LOCAL=3'd4;
always @(*) begin
    selected_port=0;
    select_valid=0;
    if(valid_ports[4]&&vc_available[4]&&credit_local>0) begin
        selected_port=LOCAL;
        select_valid=1;
    end
    else if(valid_ports[3]) begin
        if(vc_available[3]&&credit_west>0) begin
            select_valid=1;
            if(valid_ports[1]&&vc_available[1]&&credit_south>0) begin
                if(credit_west>credit_south)
                    selected_port=WEST;
                else
                    selected_port=SOUTH;
            end
            else if(valid_ports[0]&&vc_available[0]&&credit_north>0) begin
                if(credit_west>credit_north)
                    selected_port=WEST;
                else
                    selected_port=NORTH;
            end
            else
                selected_port=WEST;
        end
        else begin
            if(valid_ports[1]&&vc_available[1]&&credit_south>0) begin
                selected_port=SOUTH;
                select_valid=1;
            end
            else if(valid_ports[0]&&vc_available[0]&&credit_north>0) begin
                selected_port=NORTH;
                select_valid=1;
            end
        end
    end
    else if(valid_ports[2]) begin
        if(vc_available[2]&&credit_east>0) begin
            select_valid=1;
            if(valid_ports[1]&&vc_available[1]&&credit_south>0) begin
                if(credit_east>credit_south)
                    selected_port=EAST;
                else
                    selected_port=SOUTH;
            end
            else if(valid_ports[0]&&vc_available[0]&&credit_north>0) begin
                if(credit_east>credit_north)
                    selected_port=EAST;
                else
                    selected_port=NORTH;
            end
            else
                selected_port=EAST;
        end
        else begin
            if(valid_ports[1]&&vc_available[1]&&credit_south>0) begin
                selected_port=SOUTH;
                select_valid=1;
            end
            else if(valid_ports[0]&&vc_available[0]&&credit_north>0) begin
                selected_port=NORTH;
                select_valid=1;
            end
        end
    end
    else if(valid_ports[1]&&vc_available[1]&&credit_south>0) begin
        selected_port=SOUTH;
        select_valid=1;
    end
    else if(valid_ports[0]&&vc_available[0]&&credit_north>0) begin
        selected_port=NORTH;
        select_valid=1;
    end
end
endmodule