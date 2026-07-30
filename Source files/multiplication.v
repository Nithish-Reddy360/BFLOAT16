module multiplication (
    input [7:0] exp_A, exp_B,
    input [7:0] mantissa_A, mantissa_B,
    input sign_A, sign_B,
    output reg sign_out,
    output reg [7:0] exponent_out,
    output reg [8:0] mantissa_out 
);
    wire [15:0] product;
    wire [8:0] sum_exp; 

    // 1. Sign Logic
    always @(*) sign_out = sign_A ^ sign_B;

    // 2. Mantissa Multiplication 
    
    assign product =  mantissa_A[7:0] *  mantissa_B[7:0];

    // 3. Exponent 
    assign sum_exp = exp_A + exp_B - 8'd127;

    // 4. Normalization 
    always @(*) begin
        
        mantissa_out = product[15:7];
        exponent_out = sum_exp[7:0];
    end
endmodule