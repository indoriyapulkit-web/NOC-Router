module output_port #(parameter DATA_WIDTH=32,DEPTH=4)(
    input clk,rst,
    input [DATA_WIDTH-1:0] flit_in,
    input valid_in,vc_id_in,
    input [1:0] credit_return,
    output [DATA_WIDTH-1:0] flit_out,
    output valid_out,vc_id_out,
    output [2*$clog2(DEPTH+1)-1:0] credit_count,
    output [1:0] credit_available
);
wire [1:0] flit_sent;
assign flit_sent[0]=valid_out&&!vc_id_out;
assign flit_sent[1]=valid_out&&vc_id_out;
credit_counter #(DEPTH) vc0(clk,rst,flit_sent[0],credit_return[0],credit_count[$clog2(DEPTH+1)-1:0],credit_available[0]);
credit_counter #(DEPTH) vc1(clk,rst,flit_sent[1],credit_return[1],credit_count[2*$clog2(DEPTH+1)-1:$clog2(DEPTH+1)],credit_available[1]);
assign flit_out=flit_in;
assign valid_out=valid_in;
assign vc_id_out=vc_id_in;
endmodule
