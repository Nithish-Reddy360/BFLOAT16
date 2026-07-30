module unpacker (
    input [15:0] bfloat16_in,
    output reg sign ,
    output reg [7:0] exponent,
    output reg [7:0] mantissa
);
   always @(*)begin
   sign = bfloat16_in[15];
   exponent = bfloat16_in[14:7];
   
   mantissa = {1'b1,bfloat16_in[6:0]};
   end
   
endmodule

