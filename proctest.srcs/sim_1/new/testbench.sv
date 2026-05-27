`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/09/2026 05:08:26 PM
// Design Name: 
// Module Name: testbench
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


module testbench();
    reg [15:0] mem [0:4095]; //4096 registers 16b long

    logic [11:0] a_tb = 12'h000; //testbench version of the memory address, initialized to 0
    logic [15:0] rd_tb, wd_tb; //testbench versions of the cpu read and write data
    logic clk_tb=0, rst_n_tb=1, RWn_tb=1, end_flag_tb=0; //active low reset
    
    //assign can be above the list that is not yet pop
    assign rd_tb = mem[a_tb]; //connect read data to memory at address a_tb

    always #500ns clk_tb = ~clk_tb; // Clock with a period of 1000 time units

    initial begin //pop mem

        for (int i = 0; i < 4096; i++) begin
            mem[i] = 16'h0000;
        end

        $readmemb("testprog_fin.mem", mem);
        $display("mem pop complete, start sim");
        #100ns; //wait for 100 time units before starting reset
        rst_n_tb = 0; //do not start with reset active
        #1000ns; //hold reset for 1 clk cycle (1000 time units)
        rst_n_tb = 1; //deactivate reset
    end

    //new instance of cpu
    processor cpu0(
        .clk_cpu(clk_tb),
        .rst_n_cpu(rst_n_tb),
        .rd_cpu(rd_tb), //connect to memory read data
        .wd_cpu(wd_tb), //connect to memory write data
        .a_cpu(a_tb), //connect to memory address
        .RWn_cpu(RWn_tb), //connect to read/write signal
        .end_flag_cpu(end_flag_tb) //connect to end flag signal
    );

    always_ff @(posedge clk_tb) begin //@ list i only the list of activations
        if(!RWn_tb) begin//if write signal is active
            mem[a_tb] = wd_tb; //write to memory at address a_tb
            $display("writing to memory: address=%b, data=%b", a_tb, wd_tb);
        end

        if(end_flag_tb) begin
            $display("end flag detected, ending simulation");
            $finish; //end simulation if end flag is set
        end
    end
endmodule