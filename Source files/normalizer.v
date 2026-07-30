module normalizer(
    input  [7:0] exp_in,
    input  [8:0] mantissa_in,
    output reg [7:0] exponent_out,
    output reg [7:0] mantissa_out 
);
    reg [3:0] shift_count;
    reg [8:0] temp_mantissa;

    always @(*) begin
        shift_count = 0;
        
        if (mantissa_in == 9'b0) begin
           
            exponent_out = 8'b0;
            mantissa_out = 8'b0;
        end
        else if (mantissa_in[8] == 1'b1) begin
            exponent_out = exp_in + 1;
            mantissa_out = mantissa_in[8:1];
        end 
        else if (mantissa_in[7] == 1'b1) begin
            exponent_out = exp_in;
            mantissa_out = mantissa_in[7:0]; 
        end 
        else begin
            temp_mantissa = mantissa_in;
            while (shift_count < 8 && temp_mantissa[7] == 1'b0) begin
                shift_count = shift_count + 1;
                temp_mantissa = temp_mantissa << 1;
            end
            exponent_out = exp_in - shift_count;
            mantissa_out = temp_mantissa[7:0];
        end
    end
endmodule