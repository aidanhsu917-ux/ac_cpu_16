`timescale 1ns / 1ps

module ALU(
    input logic clk_alu, // Added clock for memory
    input logic rst_n_alu, // Added reset_n, 0 is reset
    input logic [2:0] controllercode_alu, //encoded instr
    input logic [15:0] mdinput_alu, //lowercase b
    input logic [15:0] ac_in_alu, //lowercase a in diagram
    input logic carry_reg_alu, //carry in for ADC
    output logic carryout_alu, // lets controller know that there is a carry
    output logic [15:0] out_alu //y
);

    logic [16:0] temp_sum_alu = 17'b0; //17 bits to catch the overflow
    
    always_comb begin
        //$display("enter always_comb");
        out_alu = ac_in_alu; //default case, hold the value
        carryout_alu = '0;
        temp_sum_alu = 17'b0;

        if (!rst_n_alu) 
            begin
                //$display("reset");
                out_alu = '0;
                carryout_alu = '0;  
            end

        else begin
            //$display("enter case");
            case (controllercode_alu)
                //Nota (Invert Accumulator)
                3'b000 : begin
                    out_alu = ~ac_in_alu;
                    //$display("NOT operation: ac_in=%b, out=%b", ac_in_alu, out_alu);
                end

                //INCa (Incrament Accumulator)
                3'b001 : begin
                    out_alu = ac_in_alu + 16'b1;
                    //$display("INCa operation: out=%b", out_alu);
                end

                //ADC (Add with Carry) 
                3'b010 : begin
                    temp_sum_alu = ac_in_alu + mdinput_alu + carry_reg_alu;
                    out_alu = temp_sum_alu[15:0]; // Save lower 16 bits
                    carryout_alu = temp_sum_alu[16];   // Save the 17th bit (the carry)
                    //$display("ADC operation: carry_reg=%b, out=%b", carry_reg_alu, out_alu);
                end

                //Z (Store and Clear Accumulator) 
                3'b011 : begin
                    out_alu = '0; //only needs to clear, because the storing happens in the cpu
                    //$display("Z operation: out=%b", out_alu);
                end

                //Pb (Load Accumulator) 
                3'b100 : begin
                    out_alu = mdinput_alu;
                    //$display("Pb operation: out=%b", out_alu);
                end

                3'b101: begin
                    out_alu = ac_in_alu; //default case, hold the value
                    //$display("Default operation: out=%b", out_alu);
                end
            endcase
        end
    end
endmodule