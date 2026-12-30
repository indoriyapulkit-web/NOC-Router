module crossbar_switch #(parameter PORTS=5,VCS=2,DATA_WIDTH=32)(
    input [PORTS*VCS*DATA_WIDTH-1:0] flit_in,
    input [PORTS*$clog2(PORTS*VCS)-1:0] switch_sel,
    input [PORTS-1:0] switch_valid,
    input [PORTS*VCS-1:0] allocated_vc,
    output reg [PORTS*DATA_WIDTH-1:0] flit_out,
    output reg [PORTS-1:0] valid_out,vc_id_out
);
localparam SEL_WIDTH=$clog2(PORTS*VCS);
integer i,idx;
always @(*) begin
    flit_out=0;
    valid_out=0;
    vc_id_out=0;
    for(i=0;i<PORTS;i=i+1) begin
        idx=switch_sel[i*SEL_WIDTH+:SEL_WIDTH];
        if(switch_valid[i]&&idx<PORTS*VCS) begin
            vc_id_out[i]=allocated_vc[idx];
            flit_out[i*DATA_WIDTH+:DATA_WIDTH]=flit_in[idx*DATA_WIDTH+:DATA_WIDTH];
            valid_out[i]=1;
        end
    end
end
endmodule