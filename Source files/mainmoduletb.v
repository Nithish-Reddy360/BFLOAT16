`timescale 1ns/1ps

module mainboard_tb;

    // Inputs
    reg [15:0] data_in;
    reg but_A;
    reg but_B;
    reg reset;
    reg [1:0] run;

    // Output
    wire [15:0] bfloat16_out;

    // Instantiate DUT (Device Under Test)
    mainboard uut (
        .data_in(data_in),
        .but_A(but_A),
        .but_B(but_B),
        .reset(reset),
        .run(run),
        .bfloat16_out(bfloat16_out)
    );

    // Parameters (same as DUT)
    parameter SUB = 2'b01;
    parameter ADD = 2'b10;

    // Clock (optional, since your design is not clock-based)
    reg clk;
    always #5 clk = ~clk;

    initial begin
        // Initialize
        clk = 0;
        data_in = 0;
        but_A = 0;

        but_B = 0;
        reset = 1;
        run = 2'b00;

        // Apply reset
        #10;
        reset = 1;

        // -------------------------
        // Load A
        // -------------------------
        #10;
        data_in = 16'b0100000011000000; // Example bfloat16
        but_A = 1;
        #10;
        but_A = 0;

        // -------------------------
        // Load B
        // -------------------------
        #10;
        data_in = 16'b0100000010100000;
        but_B = 1;
        #10;
        but_B = 0;

        // -------------------------
        // ADD Operation
        // -------------------------
        #20;
        run = ADD;

        #50;

        // -------------------------
        // SUB Operation
        // -------------------------
        run = SUB;

        #50;

        // -------------------------
        // Change Inputs (New Test)
        // -------------------------
        data_in = 16'b1_10000010_0010000;
        but_A = 1;
        #10;
        but_A = 0;

        data_in = 16'b0_10000001_1110000;
        but_B = 1;
        #10;
        but_B = 0;

        #20;
        run = ADD;

        #50;

        // Finish simulation
        $finish;
    end

    // Monitor values
    initial begin
        $monitor("Time=%0t | A=%b | B=%b | Run=%b | Output=%b",
                  $time, uut.reg_a, uut.reg_b, run, bfloat16_out);
    end

    // Dump waveform (for GTKWave / Vivado)
    initial begin
        $dumpfile("mainboard_tb.vcd");
        $dumpvars(0, mainboard_tb);
    end

endmodule