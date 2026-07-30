module bfloat16tohex(
    input [15:0] bfloat16_in,
    output reg [6:0] hex_out,
    input clk, 
    input reset,
    output reg [3:0] anode
);

    wire [6:0] seg_part_1, seg_part_2, seg_part_3, seg_part_4;
    reg [1:0] refresh_counter;

   
    hexdisplay h1 (.hex_in(bfloat16_in[15:12]), .seg_out(seg_part_1));
    hexdisplay h2 (.hex_in(bfloat16_in[11:8]),  .seg_out(seg_part_2));
    hexdisplay h3 (.hex_in(bfloat16_in[7:4]),   .seg_out(seg_part_3));
    hexdisplay h4 (.hex_in(bfloat16_in[3:0]),   .seg_out(seg_part_4));


    always @(posedge clk or posedge reset) begin
        if (reset)
            refresh_counter <= 2'b0;
        else
            refresh_counter <= refresh_counter + 1;
    end

   
    always @(*) begin
        case (refresh_counter)
            2'b00: begin anode = 4'b1110; hex_out = seg_part_1; end // Rightmost
            2'b01: begin anode = 4'b1101; hex_out = seg_part_2; end
            2'b10: begin anode = 4'b1011; hex_out = seg_part_3; end
            2'b11: begin anode = 4'b0111; hex_out = seg_part_4; end // Leftmost
            default: begin anode = 4'b1111; hex_out = 7'b1111111; end
        endcase
    end
endmodule