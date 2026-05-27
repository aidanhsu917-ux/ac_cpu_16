`timescale 1ns / 1ps

module controller(
    input logic [3:0] opbegin_ctrlr, //top 4 bits of ir
    input logic pos_ctrlr, //probably Z flag from ALU
    input logic clk_ctrlr,
    input logic rst_n_ctrlr, //0 is reset
    output logic [5:0] enable_ctrlr = 6'b000000, 
    //0: ir
    //1: pc
    //2: ac
    //3: ma
    //4: md
    //5: c
    output logic [3:0] mux_ctrl_ctrlr, //PC1st bit encode =0th PC2nd bit encode =1st MA=2nd A=3rd
    output logic RWn_ctrlr, //0 is W, 1 is R
    output logic end_flag_ctrlr, //checks for end 
    output logic [2:0] ALUc_ctrlr
);
    //$display("am and op set\n"); //displays ONLY for debugging
    logic [2:0] op; //opcode is top 3 bits of ir
    logic my_am; //addressing mode is last bit of ir
    
    assign op=opbegin_ctrlr[3:1];
    assign my_am=opbegin_ctrlr[0];

    //create pseudotype for states
    //$display("state data type\n");
    typedef enum {
        state0, state1, state2, state3, state4, state5, state6, state7, state8, state9, state10, state11, state12, state13, state14, state15, state16
    } state_t;

    //$display("state variables initialized\n");
    //current and next state variables of type state_t
    state_t state_now = state0, state_next = state0; //start at state0

    //always_ff(posedge clk) means "do this every posedge of clk"
    always_ff @(posedge clk_ctrlr or negedge rst_n_ctrlr) begin
        if(!rst_n_ctrlr) begin
            state_now <= state0; //use nonblocking, because this could happen at any time
            //$display("Resetting controller, state_now = %s\n", state_now.name());
        end 
        else begin
            state_now <= state_next;
            //$display("clkedge, state_now = %s\n", state_now.name());
        end
    end

    //always_comb triggers whenever any checked values update
    always_comb begin
        //when the state machine starts, turn everything off
        state_next = state_now; //latch protection to retain state
        enable_ctrlr = 6'b000000; //default no enable
        mux_ctrl_ctrlr = 4'b0000; //default a from pc
        RWn_ctrlr = 1; //default read
        end_flag_ctrlr = 0;
        ALUc_ctrlr = 3'b101; //default nothing
        //$display("state_next in always_comb = %s\n", state_next.name());
        
        case(state_now)
            state0: begin
                //$display("enter case 0\n");
                mux_ctrl_ctrlr[3] = 0; //A gets PC from mux 0 ctrl
                RWn_ctrlr = 1; //read mode
                enable_ctrlr[0] = 1'b1; //update ir
                state_next = state1;
                ALUc_ctrlr = 3'b101; //default nothing
                
                //$display("state_next in case state = %s\n", state_next.name());
                //$display("RWN in case state = %b\n", RWn_ctrlr);
                //$display("enable in case state = %b\n", enable_ctrlr);
            end 

            state1: begin
                //$display("enter case 1\n");
                //inc implementation will trigger when mux is set to 00
                mux_ctrl_ctrlr[1:0] = 2'b00;
                enable_ctrlr[1] = 1'b1; //update pc
                
                case(op)
                    3'b000: state_next = state2;
                    3'b011: state_next = state3;
                    3'b010: 
                    if (pos_ctrlr) begin
                        state_next = (my_am)? state4 : state7;
                        //$display("pos");
                    end
                    
                    else begin
                        state_next = state0;
                        //$display("not pos");
                    end

                    default: state_next = state8;

                    3'b111: begin
                        state_next = state1; //stay here
                        end_flag_ctrlr = 1; //signal end
                        //$display("end detected");
                    end

                endcase
                //$display("state_next in case state1 = %s\n", state_next.name());
                //display("enable in case state1 = %b\n", enable_ctrlr);
                //$display("mux_ctrl in case state1 = %b\n", mux_ctrl_ctrlr);
            end

            state2: begin
                //$display("enter case 2\n");
                ALUc_ctrlr = 3'b000; //NOT
                enable_ctrlr[2] = 1'b1; //update ac
                state_next = state0;
                //$display("state_next in case state2 = %s\n", state_next.name());
                //$display("ALUc in case state2 = %b\n", ALUc_ctrlr);
                //$display("enable in case state2 = %b\n", enable_ctrlr);
            end

            state3: begin
                //$display("enter case 3\n");
                ALUc_ctrlr = 3'b001; //INCA
                enable_ctrlr[2] = 1'b1;
                state_next = state0;
                //$display("state_next in case state3 = %s\n", state_next.name());
                //$display("ALUc in case state3 = %b\n", ALUc_ctrlr);
                //$display("enable in case state3 = %b\n", enable_ctrlr);
            end 

            state4: begin
                //$display("enter case 4\n");
                mux_ctrl_ctrlr[2] = 0; 
                enable_ctrlr[3] = 1'b1; //enable ma
                state_next = state5;
                //$display("state_next in case state4 = %s\n", state_next.name());
                //$display("mux_ctrl in case state4 = %b\n", mux_ctrl_ctrlr);
                //$display("enable in case state4 = %b\n", enable_ctrlr);
            end

            state5: begin
                //$display("enter case 5\n");
                read_mem_to_md(); //task to read from memory into md, sets mux and mem_ctrl for reading ma
                state_next = state6;
                //$display("state_next in case state5 = %s\n", state_next.name());
                //$display("RWn in case state5 = %b\n", RWn_ctrlr);
                //$display("enable in case state5 = %b\n", enable_ctrlr);
            end

            state6: begin
                //$display("enter case 6\n");
                mux_ctrl_ctrlr[1:0] = 2'b10; //3rd in
                enable_ctrlr[1] = 1'b1; //en pc
                state_next = state0;
                //$display("state_next in case state6 = %s\n", state_next.name());
                //$display("mux_ctrl in case state6 = %b\n", mux_ctrl_ctrlr);
                //$display("enable in case state6 = %b\n", enable_ctrlr);
            end

            state7: begin
                //$display("enter case 7\n");
                mux_ctrl_ctrlr[1:0] = 2'b01;
                enable_ctrlr[1] = 1'b1; //en pc
                state_next = state0;
                //$display("state_next in case state7 = %s\n", state_next.name());
                //$display("mux_ctrl in case state7 = %b\n", mux_ctrl_ctrlr);
                //$display("enable in case state7 = %b\n", enable_ctrlr);
            end

            state8: begin
                //$display("enter case 8\n");
                mux_ctrl_ctrlr[2] = 0;
                enable_ctrlr[3] = 1'b1; //enable ma
                state_next = (op==3'b100)? ((my_am)? state9 : state11) : state12;
                //$display("state_next in case state8 = %s\n", state_next.name());
                //$display("mux_ctrl in case state8 = %b\n", mux_ctrl_ctrlr);
                //$display("enable in case state8 = %b\n", enable_ctrlr);
            end

            state9: begin
                //$display("enter case 9\n");
                read_mem_to_md(); //task to read from memory into md, sets mux and mem_ctrl for reading ma
                state_next = state10;
                //$display("state_next in case state9 = %s\n", state_next.name());
                //$display("RWn in case state9 = %b\n", RWn_ctrlr);
                //$display("enable in case state9 = %b\n", enable_ctrlr);
            end

            state10: begin
                //$display("enter case 10\n");
                mux_ctrl_ctrlr[2] = 1;
                enable_ctrlr[3] = 1'b1;
                state_next = state11;
                //$display("state_next in case state10 = %s\n", state_next.name());
                //$display("mux_ctrl in case state10 = %b\n", mux_ctrl_ctrlr);
                //$display("enable in case state10 = %b\n", enable_ctrlr);
            end

            state11: begin
                //$display("enter case 11\n");
                RWn_ctrlr = 0;
                mux_ctrl_ctrlr[3] = 1;
                ALUc_ctrlr = 3'b011; //clear ac
                state_next = state0;
                enable_ctrlr[2] = 1'b1; //enable ac
                //$display("state_next in case state11 = %s\n", state_next.name());
                //$display("RWn in case state11 = %b\n", RWn_ctrlr);
                //$display("ALUc in case state11 = %b\n", ALUc_ctrlr);
            end

            state12: begin
                //$display("enter case 12\n");
                //ma was just updated
                read_mem_to_md(); //task to read from memory into md, sets mux and mem_ctrl for reading ma
                state_next = (my_am)? state13 : ((op==3'b001)? state15 : state16);
                //$display("state_next in case state12 = %s\n", state_next.name());
                //$display("RWn in case state12 = %b\n", RWn_ctrlr);
                //$display("enable in case state12 = %b\n", enable_ctrlr);
            end

            state13: begin
                //$display("enter case 13\n");
                mux_ctrl_ctrlr[2] = 1;
                enable_ctrlr[3] = 1'b1;
                state_next = state14;
                //$display("state_next in case state13 = %s\n", state_next.name());
                //$display("mux_ctrl in case state13 = %b\n", mux_ctrl_ctrlr);
                //$display("enable in case state13 = %b\n", enable_ctrlr);
            end

            state14: begin
                //$display("enter case 14\n");
                read_mem_to_md(); //read from memory into md, sets mux and mem_ctrl for reading ma
                state_next = (op==3'b001)? state15 : state16;
                //$display("state_next in case state14 = %s\n", state_next.name());
                //$display("RWn in case state14 = %b\n", RWn_ctrlr);
                //$display("enable in case state14 = %b\n", enable_ctrlr);
            end

            state15: begin
                //$display("enter case 15\n");
                ALUc_ctrlr = 3'b010; //ADC
                enable_ctrlr[5] = 1'b1; //enable c from last ADC
                enable_ctrlr[2] = 1'b1; //enable ac
                state_next = state0;
                //$display("state_next in case state15 = %s\n", state_next.name());
                //$display("ALUc in case state15 = %b\n", ALUc_ctrlr);
                //$display("enable in case state15 = %b\n", enable_ctrlr);
            end

            state16: begin
                //$display("enter case 16\n");
                ALUc_ctrlr = 3'b100; //LDA
                enable_ctrlr[2] = 1'b1; //enable ac
                state_next = state0;
                //$display("state_next in case state16 = %s\n", state_next.name());
                //$display("ALUc in case state16 = %b\n", ALUc_ctrlr);
                //$display("enable in case state16 = %b\n", enable_ctrlr);
            end
        endcase
    end

    task automatic read_mem_to_md();
        begin
            mux_ctrl_ctrlr[3] = 1; //ma in a mux
            RWn_ctrlr = 1; //read
            enable_ctrlr[4] = 1'b1; //update md
        end
    endtask

endmodule