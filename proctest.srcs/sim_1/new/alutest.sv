`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/09/2026 03:44:19 PM
// Design Name: 
// Module Name: alutest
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


module alutest();

logic clk_test=0;
initial forever #500ns clk_test = ~clk_test; // Clock with a period of 1000 time units

logic rst_n_test, pos_test, carryout_test; //0 is reset
logic [2:0] controllercode_test;
logic [15:0] mdinput_test, ac_in_test, out_test;

ALU testalu(
    .clk_alu(clk_test),
    .rst_n_alu(rst_n_test),
    .controllercode_alu(controllercode_test),
    .mdinput_alu(mdinput_test),
    .ac_in_alu(ac_in_test),
    .pos_alu(pos_test),
    .carryout_alu(carryout_test),
    .out_alu(out_test)
);

initial begin
    $display("start ALU test");
    rst_n_test = 0; // Start with reset active
    controllercode_test = 3'b000; // NOT operation
    ac_in_test = 16'hFFFF; // Test input for NOT

    #100; rst_n_test = 1; // Deactivate reset after 100 time units
    
    #2000;
    
    $display("finish test");
    $finish; // End simulation
end

endmodule
