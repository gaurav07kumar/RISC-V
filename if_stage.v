`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/16/2026 01:30:50 PM
// Design Name: 
// Module Name: if_stage
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module if_stage(brDecision, brTarget, fetchEnable, clk, clear, ifOut, pcOut);
    input brDecision, fetchEnable, clk, clear;
    input [31:0] brTarget;
    output [31:0] ifOut, pcOut;
    wire [31:0] ifOut, pcOut;
    
    wire [31:0] muxOut, adderOut, oldPC_out;
//    wire dffOut;
    
    mux32bit_2x1 m1(adderOut, brTarget, brDecision, muxOut);
    reg32 m2(muxOut, fetchEnable, clear, clk, oldPC_out);
    add4 m3(oldPC_out, adderOut);
//    dff m4(fetchEnable, clk, clear, dffOut);
    blk_mem_gen_0 m5(clk, fetchEnable, muxOut, ifOut);
    reg32 m6(oldPC_out, fetchEnable, clear, clk, pcOut);
    
endmodule


module dff(d, clk, clear, q);
    input d, clk, clear;
    output reg q;
    always @(posedge clk)begin
        if(clear) q <= 0;
        else q <= d;
    end
endmodule;

module mux32bit_2x1(I0, I1, sel, out);
    input [31:0] I0,I1;
    input sel;
    output reg [31:0] out;  
    
    always@(*)begin
        if(sel) out <= I1;
        else out <= I0;
    end
endmodule


module reg32(A, enable, clear, clk, out);
    input [31:0] A;
    input enable, clear, clk;
    output reg [31:0] out;
    always @(posedge clk)begin
        if(clear) out <= 0;
        else if(enable) begin
            out <= A;
        end
    end
endmodule


module add4(in, out);
    input [31:0] in;
    output reg [31:0] out;
    
    always @(*) out <= in + 4;
endmodule

