module pipo (
    input [15:0] input_data,
    input clk,
    input reset,
    input load_en,            
    output reg [15:0] output_data
);
    always @(posedge clk or posedge reset) begin
        if(reset) begin
            output_data <= 16'b0;
        end
        else if (load_en) begin 
            output_data <= input_data;
        end
    end
endmodule