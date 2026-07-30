    // `include "unpacker.v"
    // `include "addition.v"
    // `include "subraction.v"
    // `include "normalizer.v"
    // `include "bfloat16tohex.v"
    // `include "pipo.v"
    // `include "clkdiv.v"
    
    module mainboard(
        input [15:0] data_in,
        input but_A,
        input but_B,
        input reset,
        input clk,
        
        output wire [3:0]anode,
        output wire [6:0]segments,
        output wire [15:0] led 
    );
     
    parameter  SUB = 2'b01 , ADD = 2'b10 , MUL = 2'b11;
    reg [8:0] temp_mantissa_out; 
    reg [7:0] exponent_out;
    wire [15:0] reg_a,reg_b;
    wire [7:0] exp_A,exp_B;
    wire [7:0] mantissa_A,mantissa_B;
    wire [8:0] mantissa_add;
    wire [8:0] mantissa_sub;
    wire [7:0] exponent_add;
    wire [7:0] exponent_sub;
    wire [1:0] run = data_in[15:14];
    wire sign_add;
    wire sign_sub;
    wire sign_A,sign_B;
    wire [7:0] final_exp;
    wire [7:0] final_mantissa;
    reg final_sign;
    wire [15:0] bfloat16_out;
    wire clk_1khz;  
    reg store;
    wire [8:0] mantissa_mul;
    wire [7:0] exponent_mul;
    wire sign_mul;
    wire is_inf_A, is_inf_B, is_zero_A, is_zero_B, is_nan_A, is_nan_B;

    clockdivider cd (
        .clk_in(clk),
        .reset(reset),
        .clk_out(clk_1khz)
    );


    pipo register_A (
        .input_data(data_in),
        .clk(clk),            
        .reset(reset),
        .load_en(but_A),    
        .output_data(reg_a)
    );

    pipo register_B (
        .input_data(data_in),
        .clk(clk),
        .reset(reset),
        .load_en(but_B),      
        .output_data(reg_b)
    );

   
    
    unpacker u1 ( .bfloat16_in(reg_a),.exponent(exp_A),.mantissa(mantissa_A),.sign(sign_A));
    unpacker u2 ( .bfloat16_in(reg_b),.exponent(exp_B),.mantissa(mantissa_B),.sign(sign_B));
    subraction sub (
                .exp_A(exp_A),
                .exp_B(exp_B),
                .mantissa_A(mantissa_A),
                .mantissa_B(mantissa_B),
                .sign_A(sign_A),
                .sign_B(sign_B),
                .sign_out(sign_sub),
                .exponent_out(exponent_sub),
                .mantissa_out(mantissa_sub)
            );
    addition add (
                .exp_A(exp_A),
                .exp_B(exp_B),
                .mantissa_A(mantissa_A),
                .mantissa_B(mantissa_B),
                .sign_A(sign_A),
                .sign_B(sign_B),
                .sign_out(sign_add),
                .exponent_out(exponent_add),
                .mantissa_out(mantissa_add)
            );
    multiplication mul_core (
                .exp_A(exp_A), .exp_B(exp_B),
                .mantissa_A(mantissa_A), .mantissa_B(mantissa_B),
                .sign_A(sign_A), .sign_B(sign_B),
                .sign_out(sign_mul),
                .exponent_out(exponent_mul),
                .mantissa_out(mantissa_mul)
            );
    exceptionalcases exc (
                .exp_A(exp_A),
                .exp_B(exp_B),
                .mantissa_A(mantissa_A),
                .mantissa_B(mantissa_B),
                .sign_A(sign_A),
                .sign_B(sign_B),
                .is_inf_A(is_inf_A),
                .is_inf_B(is_inf_B),
                .is_zero_A(is_zero_A),
                .is_zero_B(is_zero_B),
                .is_nan_A(is_nan_A),
                .is_nan_B(is_nan_B)
            );

    always @(*) begin

        if (is_nan_A || is_nan_B) begin
            temp_mantissa_out = 9'b111111111; 
            exponent_out = 8'b11111111; 
            final_sign = 1'b0; 
        end
        else if (is_inf_A || is_inf_B) begin
            temp_mantissa_out = 9'b0;
            exponent_out = 8'b11111111; 
            final_sign = (is_inf_A && sign_A) || (is_inf_B && sign_B); 
        end
        else if (is_zero_A && is_zero_B) begin
            temp_mantissa_out = 9'b0; 
            exponent_out = 8'b00000000;
            final_sign = sign_A & sign_B;
        end
        else if (run == ADD)
        begin
            temp_mantissa_out = mantissa_add;
            exponent_out = exponent_add;
            final_sign = sign_add;
        end
        else if (run == SUB)
        begin
            temp_mantissa_out = mantissa_sub;
            exponent_out = exponent_sub;
            final_sign = sign_sub;
        end
        else if (run == MUL) 
        begin 
            temp_mantissa_out = mantissa_mul;
            exponent_out = exponent_mul;
            final_sign = sign_mul;
         end
         
        else begin
            temp_mantissa_out = 9'b0;
            exponent_out = 8'b0;
            final_sign = 1'b0;
        end
    end
        
        
    normalizer norm (
        .exp_in(exponent_out),
        .mantissa_in(temp_mantissa_out),
        .exponent_out(final_exp),
        .mantissa_out(final_mantissa)
    );
    
    
    wire is_exception = is_nan_A | is_nan_B | is_inf_A | is_inf_B | (is_zero_A & is_zero_B);
    
   
    assign bfloat16_out = is_exception ? {final_sign, exponent_out, temp_mantissa_out[6:0]}: {final_sign, final_exp[7:0], final_mantissa[6:0]};
    
     bfloat16tohex display (
        .bfloat16_in(bfloat16_out),
        .hex_out(segments),
        .clk(clk_1khz),
        .reset(reset),
        .anode(anode)
    );
     
    
    assign led[2] = bfloat16_out[15]; 
    
    assign led[1] = (bfloat16_out[14:7] == 8'h00 && bfloat16_out[6:0] == 7'h00); 
    
    assign led[0] = (bfloat16_out[14:7] == 8'hFF); 
     endmodule  
