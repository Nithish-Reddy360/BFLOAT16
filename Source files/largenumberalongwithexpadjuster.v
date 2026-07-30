  module largenumberfinder (
    input [7:0] exp_A,exp_B,
    input [7:0] mantissa_A,mantissa_B,
    input  sign_A,sign_B,
    output reg sign_out,
    output reg [7:0] diff_exp,
    output reg [7:0] exponent_out,
    output reg [7:0] mantissa_aligned,
    output wire [7:0] mantissa_baligned
  );

  reg [7:0] mantissa_baligned_temp;
  always @(*) begin
    if(exp_A > exp_B)
    begin
        diff_exp = exp_A - exp_B;
        sign_out = sign_A;
        mantissa_aligned = mantissa_A;
        mantissa_baligned_temp = mantissa_B;
        exponent_out = exp_A; 
    end
    else if(exp_B > exp_A)
    begin
        diff_exp = exp_B - exp_A;
        sign_out = sign_B; 
        mantissa_aligned = mantissa_B;
        mantissa_baligned_temp = mantissa_A; 
        exponent_out = exp_B; 
    end
    else 
    begin
        diff_exp = 8'b0; 
        if(mantissa_A > mantissa_B)
        begin
            mantissa_aligned = mantissa_A;
            mantissa_baligned_temp = mantissa_B;
            sign_out = sign_A;
            exponent_out = exp_A; 
        end
        
        else
        begin
            mantissa_aligned = mantissa_B;
            mantissa_baligned_temp = mantissa_A;
            sign_out = sign_B; 
            exponent_out = exp_B;
        end
    end
  end

grs g1 (
    .diff_exp(diff_exp),
    .mantissa_in(mantissa_baligned_temp),
    .mantissa_out(mantissa_baligned)
);
      
  endmodule