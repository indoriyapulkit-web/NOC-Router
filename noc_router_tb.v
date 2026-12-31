`timescale 1ns/1ps
module noc_router_tb;
parameter DATA_WIDTH=32,DEPTH=4,COORD_WIDTH=2;
localparam NORTH=0,SOUTH=1,EAST=2,WEST=3,LOCAL=4;
localparam HEAD=2'b00,BODY=2'b01,TAIL=2'b10,HEAD_TAIL=2'b11;
reg clk,rst;
reg [COORD_WIDTH-1:0] curr_x,curr_y;
reg [5*DATA_WIDTH-1:0] flit_in;
reg [4:0] valid_in,vc_id_in;
wire [9:0] credit_in,vc_release_in;
wire [5*DATA_WIDTH-1:0] flit_out;
wire [4:0] valid_out,vc_id_out;
wire [9:0] credit_out,vc_release_out;
reg [9:0] auto_credit,auto_release,manual_credit,manual_release;
reg [9:0] credit_enable,release_enable;
reg [31:0] expected_flit [0:255];
reg [4:0] expected_port [0:255];
reg [1:0] expected_vc [0:255];
reg [7:0] previous_tag [0:255];
reg expected_valid [0:255],seen [0:255];
integer expected_credit [0:9],actual_credit [0:9];
integer expected_release [0:9],actual_release [0:9];
integer expected_count,received_count;
integer errors,passed,failed,test_no;
integer i,m,n,idx,tag;
reg [31:0] received_flit;
reg [639:0] test_name;

noc_router #(DATA_WIDTH,DEPTH,COORD_WIDTH) dut(clk,rst,curr_x,curr_y,flit_in,valid_in,vc_id_in,credit_in,vc_release_in,flit_out,valid_out,vc_id_out,credit_out,vc_release_out);

assign credit_in=auto_credit|manual_credit;
assign vc_release_in=auto_release|manual_release;

initial clk=0;
always #5 clk=~clk;

always@(posedge clk or posedge rst) begin
    if(rst) begin
        auto_credit<=0;
        auto_release<=0;
    end
    else begin
        auto_credit<=0;
        auto_release<=0;
        for(m=0;m<5;m=m+1) begin
            if(valid_out[m]===1'b1) begin
                if(vc_id_out[m]===1'b0||vc_id_out[m]===1'b1) begin
                    auto_credit[m*2+vc_id_out[m]]<=credit_enable[m*2+vc_id_out[m]];
                    if(flit_out[m*32+30+:2]==TAIL||flit_out[m*32+30+:2]==HEAD_TAIL)
                        auto_release[m*2+vc_id_out[m]]<=release_enable[m*2+vc_id_out[m]];
                end
            end
        end
    end
end

always@(posedge clk) begin
    if(!rst) begin
        for(n=0;n<10;n=n+1) begin
            if(credit_out[n]===1'b1)
                actual_credit[n]=actual_credit[n]+1;
            if(vc_release_out[n]===1'b1)
                actual_release[n]=actual_release[n]+1;
        end
        for(n=0;n<5;n=n+1) begin
            if(valid_out[n]===1'b1) begin
                received_flit=flit_out[n*32+:32];
                tag=received_flit[7:0];
                if((^received_flit)===1'bx) begin
                    $display("ERROR: Unknown value in outgoing flit");
                    errors=errors+1;
                end
                else if(!expected_valid[tag]) begin
                    $display("ERROR: Unexpected flit %h",received_flit);
                    errors=errors+1;
                end
                else if(seen[tag]) begin
                    $display("ERROR: Duplicate flit, tag=%0d",tag);
                    errors=errors+1;
                end
                else begin
                    seen[tag]=1;
                    received_count=received_count+1;
                    if(received_flit!==expected_flit[tag]) begin
                        $display("ERROR: Flit data mismatch, tag=%0d",tag);
                        errors=errors+1;
                    end
                    if(expected_port[tag][n]!==1'b1) begin
                        $display("ERROR: Incorrect output port, tag=%0d port=%0d",tag,n);
                        errors=errors+1;
                    end
                    if(expected_vc[tag][vc_id_out[n]]!==1'b1) begin
                        $display("ERROR: Incorrect output VC, tag=%0d",tag);
                        errors=errors+1;
                    end
                    if(previous_tag[tag]!=0&&!seen[previous_tag[tag]]) begin
                        $display("ERROR: Packet ordering violation, tag=%0d",tag);
                        errors=errors+1;
                    end
                    $display("Received: tag=%0d port=%0d VC=%0d data=%h time=%0t",tag,n,vc_id_out[n],received_flit,$time);
                end
            end
        end
    end
end

task begin_test;
    input [639:0] name;
    begin
        @(negedge clk);
        rst=1;
        valid_in=0;
        vc_id_in=0;
        flit_in=0;
        manual_credit=0;
        manual_release=0;
        credit_enable=10'b1111111111;
        release_enable=10'b1111111111;
        expected_count=0;
        received_count=0;
        errors=0;
        test_no=test_no+1;
        test_name=name;
        for(i=0;i<256;i=i+1) begin
            expected_valid[i]=0;
            expected_flit[i]=0;
            expected_port[i]=0;
            expected_vc[i]=0;
            previous_tag[i]=0;
            seen[i]=0;
        end
        for(i=0;i<10;i=i+1) begin
            expected_credit[i]=0;
            actual_credit[i]=0;
            expected_release[i]=0;
            actual_release[i]=0;
        end
        repeat(4) @(negedge clk);
        rst=0;
        $display("\n==============================================");
        $display("TEST %0d: %0s",test_no,test_name);
        $display("==============================================");
    end
endtask

task inject;
    input integer input_port_id,input_vc_id;
    input [1:0] flit_type,dest_x,dest_y;
    input [7:0] flit_tag;
    input [4:0] port_mask;
    input [1:0] vc_mask;
    input [7:0] prev_tag;
    reg [31:0] data;
    begin
        data={flit_type,dest_x,dest_y,curr_x,curr_y,14'd0,flit_tag};
        flit_in[input_port_id*32+:32]=data;
        valid_in[input_port_id]=1;
        vc_id_in[input_port_id]=input_vc_id;
        expected_flit[flit_tag]=data;
        expected_port[flit_tag]=port_mask;
        expected_vc[flit_tag]=vc_mask;
        previous_tag[flit_tag]=prev_tag;
        expected_valid[flit_tag]=1;
        expected_count=expected_count+1;
        idx=input_port_id*2+input_vc_id;
        expected_credit[idx]=expected_credit[idx]+1;
        if(flit_type==TAIL||flit_type==HEAD_TAIL)
            expected_release[idx]=expected_release[idx]+1;
        $display("Injected: tag=%0d input=%0d VC=%0d dest=(%0d,%0d)",flit_tag,input_port_id,input_vc_id,dest_x,dest_y);
    end
endtask

task advance;
    begin
        @(negedge clk);
        valid_in=0;
        flit_in=0;
        vc_id_in=0;
    end
endtask

task wait_received;
    input integer target,timeout;
    integer cycles;
    begin
        cycles=0;
        while(received_count<target&&cycles<timeout) begin
            @(negedge clk);
            cycles=cycles+1;
        end
        if(received_count<target) begin
            $display("ERROR: Timeout. Expected=%0d Received=%0d",target,received_count);
            errors=errors+1;
        end
    end
endtask

task finish_test;
    begin
        wait_received(expected_count,200);
        repeat(10) @(negedge clk);
        if(received_count!=expected_count) begin
            $display("ERROR: Total flit count mismatch");
            errors=errors+1;
        end
        for(i=0;i<256;i=i+1) begin
            if(expected_valid[i]&&!seen[i]) begin
                $display("ERROR: Missing flit, tag=%0d",i);
                errors=errors+1;
            end
        end
        for(i=0;i<10;i=i+1) begin
            if(expected_credit[i]!=actual_credit[i]) begin
                $display("ERROR: Credit return mismatch at input VC %0d, expected=%0d actual=%0d",i,expected_credit[i],actual_credit[i]);
                errors=errors+1;
            end
            if(expected_release[i]!=actual_release[i]) begin
                $display("ERROR: VC release mismatch at input VC %0d, expected=%0d actual=%0d",i,expected_release[i],actual_release[i]);
                errors=errors+1;
            end
        end
        if(errors==0) begin
            passed=passed+1;
            $display("TEST %0d PASSED: %0s",test_no,test_name);
        end
        else begin
            failed=failed+1;
            $display("TEST %0d FAILED: %0s, errors=%0d",test_no,test_name,errors);
        end
    end
endtask

initial begin
    rst=1;
    curr_x=2'd1;
    curr_y=2'd1;
    flit_in=0;
    valid_in=0;
    vc_id_in=0;
    manual_credit=0;
    manual_release=0;
    credit_enable=0;
    release_enable=0;
    passed=0;
    failed=0;
    test_no=0;

    begin_test("Local packet delivery");
    inject(NORTH,0,HEAD_TAIL,1,1,1,5'b10000,2'b01,0);
    advance;
    finish_test;

    begin_test("North routing");
    inject(LOCAL,0,HEAD_TAIL,1,0,1,5'b00001,2'b01,0);
    advance;
    finish_test;

    begin_test("South routing");
    inject(LOCAL,0,HEAD_TAIL,1,3,1,5'b00010,2'b01,0);
    advance;
    finish_test;

    begin_test("East routing");
    inject(LOCAL,0,HEAD_TAIL,3,1,1,5'b00100,2'b01,0);
    advance;
    finish_test;

    begin_test("West routing");
    inject(LOCAL,0,HEAD_TAIL,0,1,1,5'b01000,2'b01,0);
    advance;
    finish_test;

    begin_test("Fully adaptive minimal routing");
    inject(LOCAL,1,HEAD_TAIL,3,0,1,5'b00101,2'b10,0);
    advance;
    finish_test;

    begin_test("Multi-flit packet and ordering");
    inject(LOCAL,0,HEAD,3,1,1,5'b00100,2'b01,0);
    advance;
    inject(LOCAL,0,BODY,3,1,2,5'b00100,2'b01,1);
    advance;
    inject(LOCAL,0,BODY,3,1,3,5'b00100,2'b01,2);
    advance;
    inject(LOCAL,0,TAIL,3,1,4,5'b00100,2'b01,3);
    advance;
    finish_test;

    begin_test("Multiple inputs competing for east output");
    inject(NORTH,0,HEAD_TAIL,3,1,1,5'b00100,2'b01,0);
    inject(SOUTH,0,HEAD_TAIL,3,1,2,5'b00100,2'b01,0);
    inject(WEST,0,HEAD_TAIL,3,1,3,5'b00100,2'b01,0);
    inject(LOCAL,0,HEAD_TAIL,3,1,4,5'b00100,2'b01,0);
    advance;
    finish_test;

    begin_test("Independent output port transmissions");
    inject(NORTH,0,HEAD_TAIL,1,3,1,5'b00010,2'b01,0);
    inject(SOUTH,0,HEAD_TAIL,1,0,2,5'b00001,2'b01,0);
    inject(WEST,0,HEAD_TAIL,3,1,3,5'b00100,2'b01,0);
    inject(EAST,0,HEAD_TAIL,0,1,4,5'b01000,2'b01,0);
    inject(LOCAL,0,HEAD_TAIL,1,1,5,5'b10000,2'b01,0);
    advance;
    finish_test;

    begin_test("Credit exhaustion and recovery");
    credit_enable[EAST*2]=0;
    inject(LOCAL,0,HEAD,3,1,1,5'b00100,2'b01,0);
    advance;
    inject(LOCAL,0,BODY,3,1,2,5'b00100,2'b01,1);
    advance;
    inject(LOCAL,0,BODY,3,1,3,5'b00100,2'b01,2);
    advance;
    inject(LOCAL,0,BODY,3,1,4,5'b00100,2'b01,3);
    advance;
    wait_received(4,100);
    inject(LOCAL,0,TAIL,3,1,5,5'b00100,2'b01,4);
    advance;
    repeat(15) @(negedge clk);
    if(received_count!=4) begin
        $display("ERROR: Router transmitted without available credit");
        errors=errors+1;
    end
    else
        $display("Credit exhaustion check PASSED");
    manual_credit[EAST*2]=1;
    @(negedge clk);
    manual_credit=0;
    finish_test;

    begin_test("VC reservation and release");
    release_enable[EAST*2]=0;
    inject(NORTH,0,HEAD_TAIL,3,1,1,5'b00100,2'b01,0);
    inject(SOUTH,0,HEAD_TAIL,3,1,2,5'b00100,2'b01,0);
    advance;
    wait_received(1,100);
    repeat(15) @(negedge clk);
    if(received_count!=1) begin
        $display("ERROR: Reserved VC allocated before release");
        errors=errors+1;
    end
    else
        $display("VC reservation check PASSED");
    manual_release[EAST*2]=1;
    @(negedge clk);
    manual_release=0;
    finish_test;

    begin_test("Adaptive routing with busy east VC");
    release_enable[EAST*2+1]=0;
    inject(WEST,1,HEAD_TAIL,3,1,1,5'b00100,2'b10,0);
    advance;
    wait_received(1,100);
    inject(LOCAL,1,HEAD_TAIL,3,0,2,5'b00001,2'b10,0);
    advance;
    finish_test;

    begin_test("Adaptive to escape VC fallback");
    release_enable[EAST*2+1]=0;
    inject(WEST,1,HEAD_TAIL,3,1,1,5'b00100,2'b10,0);
    advance;
    wait_received(1,100);
    inject(LOCAL,1,HEAD_TAIL,3,1,2,5'b00100,2'b01,0);
    advance;
    finish_test;

    $display("\n==============================================");
    $display("           FINAL TEST SUMMARY");
    $display("==============================================");
    $display("Total tests  : %0d",test_no);
    $display("Tests passed : %0d",passed);
    $display("Tests failed : %0d",failed);
    if(failed==0)
        $display("RESULT: ALL TEST CASES PASSED");
    else
        $display("RESULT: SOME TEST CASES FAILED");
    $display("==============================================");
    $finish;
end

initial begin
    #100000;
    $display("ERROR: Global simulation timeout");
    $finish;
end
endmodule