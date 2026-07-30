module clockdivider(
    input clk_in,
    input reset,
    output reg clk_out
);
    reg [15:0] count;

    always @(posedge clk_in or posedge reset) begin
        if(reset) begin
            clk_out <= 1'b0;
            count <= 16'b0;
        end
        else begin 
            if (count == 16'd49999) begin
                clk_out <= ~clk_out;
                count <= 16'b0;
            end
            else begin
                count <= count + 1;
            end
        end
    end
endmodule