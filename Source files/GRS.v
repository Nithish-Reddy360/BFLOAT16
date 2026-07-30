module grs(
    input [7:0] diff_exp,
    input [7:0] mantissa_in,
    output reg [7:0] mantissa_out

);

    reg [15:0] extended_mant;
    reg G, R, S;
    reg [7:0] aligned_mant;


always @(*) begin
    
    extended_mant = {mantissa_in, 8'b0} >> diff_exp;
     
    aligned_mant = extended_mant[15:8];

    G = extended_mant[7]; 
    R = extended_mant[6]; 
    S = |extended_mant[5:0]; 

    if(G == 1'b0)
    begin
        mantissa_out = aligned_mant; 
    end
    else if(G == 1'b1 &&( R == 1'b1 || S == 1'b1))
    begin
        mantissa_out = aligned_mant + 1; 
    end
    else begin
        
        if(aligned_mant[0] == 1)
        begin
            mantissa_out = aligned_mant + 1'b1;
        end
        else
        begin
            mantissa_out = aligned_mant;
        end
    end
end
endmodule