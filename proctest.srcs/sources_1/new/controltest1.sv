`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/08/2026 04:52:30 PM
// Design Name: 
// Module Name: controltest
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


module controltest();
    logic loc_clk=0;
    always #500ns loc_clk = ~loc_clk; // Clock with a period of 1000 time units

//local vars
    logic [3:0] loc_opbegin, loc_mux_ctrl = 4'b0000; // Initialize opbegin to a default value
    logic loc_reset, loc_carry_flag, loc_RWn, loc_mem_ctrl, loc_pos;
    logic [2:0] loc_enable, loc_ALUc;

//new instance of controller
    controller controller0(
        .opbegin(loc_opbegin), //.port name(local var)
        .pos(loc_pos),
        .clk(loc_clk),
        .reset(loc_reset),
        .carry_flag(loc_carry_flag),
        .enable(loc_enable),
        .mux_ctrl(loc_mux_ctrl),
        .RWn(loc_RWn),
        .ALUc(loc_ALUc),
        .mem_ctrl(loc_mem_ctrl)
    );

//test for NOT
initial begin
    $display("Testing NOT operation");
    loc_reset = 1; // Start with reset active
    loc_opbegin = 4'b0000; //test NOT
    loc_pos = 0;
    loc_carry_flag = 0;
    
    #100
    
    loc_reset=0;
    
    #2000
    
    $display("Final enable = %b", loc_enable);
    $display("Final mux_ctrl = %b", loc_mux_ctrl);
    $display("Final RWn = %b", loc_RWn);
    $display("Final ALUc = %b", loc_ALUc);
    $display("Final mem_ctrl = %b", loc_mem_ctrl);
    
end
endmodule
