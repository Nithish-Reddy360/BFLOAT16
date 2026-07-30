`timescale 1ns/1ps

module mainboard_tb;

    // Inputs
    reg [15:0] data_in;
    reg but_A;
    reg but_B;
    reg reset;
    reg [1:0] run;
    reg clk;

    // Output
    wire [15:0] bfloat16_out;

    // Instantiate DUT (Device Under Test)
    mainboard uut (
        .data_in(data_in),
        .but_A(but_A),
        .but_B(but_B),
        .reset(reset),
        .clk(clk),           // Fixed: Wired the clock to the DUT
        .run(run),
        .bfloat16_out(bfloat16_out)
    );

    // Parameters
    parameter SUB = 2'b01;
    parameter ADD = 2'b10;
    parameter MUL = 2'b11;

    // Clock generation (100MHz)
    always #5 clk = ~clk;

    initial begin
        // Initialize
        clk = 0;
        data_in = 0;
        but_A = 0;
        but_B = 0;
        reset = 1;
        run = 2'b00;

        // Apply and release reset
        #20;
        reset = 0; // Fixed: Must release reset for PIPO registers to work
        #20;

        // ---------------------------------------------------------
        // Test 1: 1.0 + 1.0 = 2.0 (0x4000)
        // ---------------------------------------------------------
        $display("\n--- Test 1: 1.0 + 1.0 ---");
        data_in = 16'h3F80; // 1.0
        but_A = 1; #10; but_A = 0; #10;
        
        data_in = 16'h3F80; // 1.0
        but_B = 1; #10; but_B = 0; #10;
        
        run = ADD;
        #50;

        // ---------------------------------------------------------
        // Test 2: 2.0 - 1.0 = 1.0 (0x3F80)
        // ---------------------------------------------------------
        $display("\n--- Test 2: 2.0 - 1.0 ---");
        data_in = 16'h4000; // 2.0
        but_A = 1; #10; but_A = 0; #10;
        
        data_in = 16'h3F80; // 1.0
        but_B = 1; #10; but_B = 0; #10;
        
        run = SUB;
        #50;

        // ---------------------------------------------------------
        // Test 3: 0.5 + (-0.5) = 0.0 (0x0000)
        // ---------------------------------------------------------
        $display("\n--- Test 3: 0.5 + (-0.5) ---");
        data_in = 16'h3F00; // 0.5
        but_A = 1; #10; but_A = 0; #10;
        
        data_in = 16'hBF00; // -0.5
        but_B = 1; #10; but_B = 0; #10;
        
        run = ADD;
        #50;

        // ---------------------------------------------------------
        // Test 4: Infinity + 1.0 = Infinity (0x7F80)
        // ---------------------------------------------------------
        $display("\n--- Test 4: Infinity + 1.0 ---");
        data_in = 16'h7F80; // +Infinity
        but_A = 1; #10; but_A = 0; #10;
        
        data_in = 16'h3F80; // 1.0
        but_B = 1; #10; but_B = 0; #10;
        
        run = ADD;
        #50;

        // ---------------------------------------------------------
        // Test 5: NaN + 1.0 = NaN (e.g., 0x7FFF)
        // ---------------------------------------------------------
        $display("\n--- Test 5: NaN + 1.0 ---");
        data_in = 16'h7FFF; // NaN
        but_A = 1; #10; but_A = 0; #10;
        
        data_in = 16'h3F80; // 1.0
        but_B = 1; #10; but_B = 0; #10;
        
        run = ADD;
        #50;

        // ---------------------------------------------------------
        // Test 6: -1.0 + 2.0 = 1.0 (0x3F80)
        // ---------------------------------------------------------
        $display("\n--- Test 6: -1.0 + 2.0 ---");
        data_in = 16'hBF80; // -1.0
        but_A = 1; #10; but_A = 0; #10;
        
        data_in = 16'h4000; // 2.0
        but_B = 1; #10; but_B = 0; #10;
        
        run = ADD;
        #50;

        // Finish simulation
        $display("\n--- Simulation Complete ---");
        $finish;
    end

    // Monitor values (Changed to %h for easy Hexadecimal reading)
    initial begin
        $monitor("Time=%0t | A=%h | B=%h | Run=%b | Output=%h",
                  $time, uut.reg_a, uut.reg_b, run, bfloat16_out);
    end

    // Dump waveform (for GTKWave / Vivado)
    initial begin
        $dumpfile("mainboard_tb.vcd");
        $dumpvars(0, mainboard_tb);
    end

endmodule