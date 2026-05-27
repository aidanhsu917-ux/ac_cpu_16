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
    initial forever #500ns loc_clk = ~loc_clk; // Clock with a period of 1000 time units

//local vars
    logic [3:0] loc_opbegin = 4'b0000, loc_mux_ctrl = 4'b0000; // Initialize opbegin to a default value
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
        $display("start simulation");
        loc_reset = 1;
        loc_opbegin = 4'b0000;
        loc_pos = 0;
        loc_carry_flag = 0;
        
        #100; loc_reset = 0;
        
        repeat(20) begin
            @(posedge loc_clk);
            $display("Clock edge at time %0t, state_now=%0d", $time, controller0.state_now);
        end
        $display("end of simulation");
        $finish;
    end
endmodule
