`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/10/2026 05:40:08 PM
// Design Name: 
// Module Name: cputest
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


module cputest();
    //local var
    logic clk_test = 0, rst_n_test = 1; //unbussed
    logic [15:0] rd_test, wd_test; //bus 16
    logic [11:0] a_test; //bus 12

    //init clk
    initial forever #500ns clk_test = ~clk_test;

    //fresh cpu instance
    processor cpu0(
        .clk_cpu(clk_test),
        .rst_n_cpu(rst_n_test),
        .rd_cpu(rd_test),
        .wd_cpu(wd_test),
        .a_cpu(a_test)
    );

    

endmodule
