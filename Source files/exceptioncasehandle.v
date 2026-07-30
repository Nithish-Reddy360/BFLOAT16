module exceptionalcases(
    input [7:0] exp_A, exp_B,
    input [7:0] mantissa_A, mantissa_B,
    input sign_A, sign_B,
    output reg is_inf_A, is_inf_B, is_zero_A, is_zero_B, is_nan_A, is_nan_B
);
always @(*) begin
    
    is_nan_A = (exp_A == 8'b11111111) && (mantissa_A[6:0] != 7'b0000000);
    is_nan_B = (exp_B == 8'b11111111) && (mantissa_B[6:0] != 7'b0000000);


    is_inf_A = (exp_A == 8'b11111111) && (mantissa_A[6:0] == 7'b0000000);
    is_inf_B = (exp_B == 8'b11111111) && (mantissa_B[6:0] == 7'b0000000);


    is_zero_A = (exp_A == 8'b00000000) && (mantissa_A[6:0] == 7'b0000000);
    is_zero_B = (exp_B == 8'b00000000) && (mantissa_B[6:0] == 7'b0000000);
end
endmodule