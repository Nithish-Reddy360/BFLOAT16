module addition (
    input  [7:0] exp_A,exp_B,
    input [7:0] mantissa_A,mantissa_B,
    input  sign_A,sign_B,
    output reg sign_out,
    output reg [7:0] exponent_out,
    output reg [8:0] mantissa_out
);


wire [7:0]mantissa_aligned, mantissa_baligned;
wire sign_out_temp;
wire [7:0] exponent_out_temp;
largenumberfinder l1 (
    .exp_A(exp_A),
    .exp_B(exp_B),
    .mantissa_A(mantissa_A),
    .mantissa_B(mantissa_B),
    .sign_A(sign_A),
    .sign_B(sign_B),
    .sign_out(sign_out_temp),
    .exponent_out(exponent_out_temp),
    .mantissa_aligned(mantissa_aligned),
    .mantissa_baligned(mantissa_baligned)
);
  
 always @(*) begin
 
if (sign_A == sign_B)
    begin
        mantissa_out = mantissa_aligned + mantissa_baligned;
        sign_out = sign_A; 
        exponent_out = exponent_out_temp;
    end
    else
    begin
         mantissa_out = mantissa_aligned - mantissa_baligned;
        sign_out = sign_out_temp; 
        exponent_out = exponent_out_temp; 
    end
end
   
endmodule