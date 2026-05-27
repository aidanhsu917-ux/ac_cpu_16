`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/09/2026 03:08:14 PM
// Design Name: 
// Module Name: processor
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


module processor(
    //cpu interface with mem
    input logic clk_cpu, //clk is not made in cpu
    input logic rst_n_cpu, //0 is reset
    input logic [15:0] rd_cpu,
    output logic [15:0] wd_cpu,
    output logic [11:0] a_cpu,
    output logic RWn_cpu,
    output logic end_flag_cpu
);

    logic [15:0] ac_now_cpu, md_now_cpu, ir_now_cpu; //initialize pc to 0, first address of instr in mem
    logic [15:0] ac_next_cpu; //define next states on new line
    logic c_now_cpu, c_next_cpu = 1'b0, pos_cpu;
    logic [11:0] ma_now_cpu = 12'h000, ma_next_cpu, inc_line_cpu, pc_now_cpu = 12'h000, pc_next_cpu = 12'h000;
    logic [5:0] enable_cpu;
    logic [2:0] aluc_cpu;
    logic [3:0] mux_ctrl_cpu;

    assign wd_cpu = ac_now_cpu; //write data is always the current ac, since we only write from the ac
    assign pos_cpu = (ac_now_cpu != 16'd0) && (ac_now_cpu[15] == 1'b0); //1=positive 0=negative :Tells the controller if the accumulator is positive or negative
    //assign pos_cpu = (ac_now_cpu > 16'd0); //1=positive 0=negative :Tells the controller if the accumulator is positive or negative

    //new instance submods
    controller controller0(
        .opbegin_ctrlr(ir_now_cpu[15:12]), //top 4 bits of ir go to opbegin
        .pos_ctrlr(pos_cpu),
        .clk_ctrlr(clk_cpu),
        .rst_n_ctrlr(rst_n_cpu), 
        .enable_ctrlr(enable_cpu), //enable signals for register updates
        .mux_ctrl_ctrlr(mux_ctrl_cpu), 
        .RWn_ctrlr(RWn_cpu), 
        .end_flag_ctrlr(end_flag_cpu), //signal to indicate end of program
        .ALUc_ctrlr(aluc_cpu)
    );

    ALU alu0(
        .clk_alu(clk_cpu), //use cpu clock placeholder var for alu
        .rst_n_alu(rst_n_cpu),
        .controllercode_alu(aluc_cpu), 
        .mdinput_alu(md_now_cpu),
        .ac_in_alu(ac_now_cpu),
        .carry_reg_alu(c_now_cpu),
        .carryout_alu(c_next_cpu), //carryout is the carry flag from the ALU
        .out_alu(ac_next_cpu) //output goes to next_ac, wait for en
    );

    //we make the muxes
    mux2 ma_mux(
        .a_mux2(ir_now_cpu[11:0]), //ir[11:0] goes to a
        .b_mux2(md_now_cpu[11:0]), //md[11:0] goes to b
        .sel_mux2(mux_ctrl_cpu[2]), //mux control from controller
        .y_mux2(ma_next_cpu) //output goes to ma, wait for en
    );

    //pc is 12b by def
    mux2 a_mux(
        .a_mux2(pc_now_cpu), //pc goes to a
        .b_mux2(ma_now_cpu), //ma goes to b
        .sel_mux2(mux_ctrl_cpu[3]), //mux control from controller
        .y_mux2(a_cpu) //output goes to a, wait for en
    );

    mux3 pc_mux(
        .a_mux3(inc_line_cpu), //incremented pc
        .b_mux3(ir_now_cpu[11:0]), //ir bottom bits
        .c_mux3(md_now_cpu[11:0]), //md
        .sel_mux3(mux_ctrl_cpu[1:0]), //mux control from controller
        .y_mux3(pc_next_cpu) //output goes to next pc, wait for en
    );

    inc inc0(
        .pc_now_inc(pc_now_cpu),
        .inc_line_inc(inc_line_cpu)
    );




    /*
    INTERNAL REGISTERS
    */




    //en support for cpu reg
    always_ff @(posedge clk_cpu or negedge rst_n_cpu) begin //ac en support
        if (!rst_n_cpu) begin
            //$display("resetting ac\n");
            ac_now_cpu <= '0; //int literal size match for 0 init
        end 
        else if (enable_cpu[2]) begin
            //$display("updating ac to %b\n", ac_next_cpu);
            ac_now_cpu <= ac_next_cpu;
        end
    end

    always_ff @(posedge clk_cpu or negedge rst_n_cpu) begin // pc en support
        if (!rst_n_cpu) begin
            //$display("resetting pc\n");
            pc_now_cpu <= '0; //int literal size match for 0 init
        end 
        else if (enable_cpu[1]) begin
            //$display("updating pc to %b\n", pc_next_cpu);
            pc_now_cpu <= pc_next_cpu; //regardlss, update pc
        end
    end

    always_ff @(posedge clk_cpu or negedge rst_n_cpu) begin //md en support
        if (!rst_n_cpu) begin
            //$display("resetting md\n");
            md_now_cpu <= '0; //int literal size match for 0 init
        end 
        else if (enable_cpu[4]) begin
            //$display("updating md to %b\n", rd_cpu);
            md_now_cpu <= rd_cpu;
        end
    end

    always_ff @(posedge clk_cpu or negedge rst_n_cpu) begin //ir en support
        if (!rst_n_cpu) begin
            //$display("resetting ir\n");
            ir_now_cpu <= '0; //int literal size match for 0 init
        end 
        else if (enable_cpu[0]) begin
            //$display("updating ir to %b\n", rd_cpu);
            ir_now_cpu <= rd_cpu; //ir always takes rd data, which is the instruction from mem
        end
    end

    always_ff @(posedge clk_cpu or negedge rst_n_cpu) begin //c en support
        if (!rst_n_cpu) begin
            //$display("resetting c\n");
            c_now_cpu <= '0; //int literal size match for 0 init
        end 
        else if (enable_cpu[5]) begin
            //$display("updating c to %b\n", c_next_cpu);
            c_now_cpu <= c_next_cpu;
        end
    end

    always_ff @(posedge clk_cpu or negedge rst_n_cpu) begin //ma en support
        if (!rst_n_cpu) begin
            //$display("resetting ma\n");
            ma_now_cpu <= '0; //int literal size match for 0 init
        end 
        else if (enable_cpu[3]) begin
            //$display("updating ma to %b\n", ma_next_cpu);
            ma_now_cpu <= ma_next_cpu;
        end
    end

endmodule




/*
END OF PROCESSOR CORE
*/



/*
OTHER MODULES
*/

module mux2(
    input logic [11:0] a_mux2, 
    input logic [11:0] b_mux2, 
    input logic sel_mux2, 
    output logic [11:0] y_mux2
    );

    assign y_mux2 = (sel_mux2)? b_mux2 : a_mux2; //true, then false
endmodule

module mux3(
    input logic [11:0] a_mux3, 
    input logic [11:0] b_mux3, 
    input logic [11:0] c_mux3,
    input logic [1:0] sel_mux3,
    output logic [11:0] y_mux3
);
    always_comb begin
        case(sel_mux3)
            2'b00: y_mux3 = a_mux3; //inc
            2'b01: y_mux3 = b_mux3; //ir
            2'b10: y_mux3 = c_mux3; //md
            default: y_mux3 = 12'hxxx; //x for undefined
        endcase 
    end
endmodule

module inc(
    input logic [11:0] pc_now_inc,
    output logic [11:0] inc_line_inc
);
    assign inc_line_inc = pc_now_inc + 1;
endmodule