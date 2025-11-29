`timescale 1ns/1ps

module DRAM_tb;

//----------------------
// DUT (Device Under Test) Signals
//----------------------
reg [9:0] MA;
reg RAS_N;
reg CAS_N;
reg LWE_N;
reg UWE_N;
reg OE_N;
wire [15:0] DATA;

//----------------------
// Bidirectional bus handling
//----------------------
reg [15:0] data_out;
reg data_drive;

assign DATA = data_drive ? data_out : 16'bz;

//----------------------
// Instantiate DRAM
//----------------------
DRAM uut (
    .DATA(DATA),
    .MA(MA),
    .RAS_N(RAS_N),
    .CAS_N(CAS_N),
    .LWE_N(LWE_N),
    .UWE_N(UWE_N),
    .OE_N(OE_N)
);

//----------------------
// Testbench Process
//----------------------
initial begin
    $display("==== DRAM TEST START ====");
    $dumpfile("DRAM_tb.vcd");
    $dumpvars(0, DRAM_tb);

    // Initialize signals
    RAS_N = 1; CAS_N = 1; LWE_N = 1; UWE_N = 1; OE_N = 1;
    MA = 10'b0;
    data_drive = 0;
    data_out = 16'b0;
    #20;

    //----------------------
    // Step 1: Row Address Latch (RAS falling)
    //----------------------
    $display("\n--- Row address phase ---");
    MA = 10'b0000001010;  // Row address = 10
    RAS_N = 0;
    #10;

    //----------------------
    // Step 2: Column + Write Cycle
    //----------------------
    $display("\n--- Write full word ---");
    MA = 10'b0000011001;  // Column = 0x19
    CAS_N = 0;
    data_out = 16'hABCD;
    data_drive = 1;
    LWE_N = 0; UWE_N = 0; // full word write
    #20;

    // End write
    CAS_N = 1; LWE_N = 1; UWE_N = 1;
    data_drive = 0;
    #10;

    //----------------------
    // Step 3: Read Cycle
    //----------------------
    $display("\n--- Read full word ---");
    CAS_N = 0; OE_N = 0;
    #20;
    $display("READ DATA = %h", DATA);
    CAS_N = 1; OE_N = 1;
    #10;

    //----------------------
    // Step 4: Lower Byte Write
    //----------------------
    $display("\n--- Write lower byte only ---");
    CAS_N = 0;
    data_out = 16'h00EE;
    data_drive = 1;
    LWE_N = 0; UWE_N = 1; // lower byte write
    #20;
    CAS_N = 1; LWE_N = 1;
    data_drive = 0;
    #10;

    //----------------------
    // Step 5: Read after lower byte write
    //----------------------
    $display("\n--- Read after lower byte write ---");
    CAS_N = 0; OE_N = 0;
    #20;
    $display("READ DATA = %h", DATA);
    CAS_N = 1; OE_N = 1;
    #10;

    //----------------------
    // Step 6: Upper Byte Write
    //----------------------
    $display("\n--- Write upper byte only ---");
    CAS_N = 0;
    data_out = 16'hFF00;
    data_drive = 1;
    LWE_N = 1; UWE_N = 0; // upper byte write
    #20;
    CAS_N = 1; UWE_N = 1;
    data_drive = 0;
    #10;

    //----------------------
    // Step 7: Read after upper byte write
    //----------------------
    $display("\n--- Read after upper byte write ---");
    CAS_N = 0; OE_N = 0;
    #20;
    $display("READ DATA = %h", DATA);
    CAS_N = 1; OE_N = 1;
    #10;

    //----------------------
    // End simulation
    //----------------------
    RAS_N = 1;
    $display("\n==== DRAM TEST END ====");
    #20;
    $finish;
end

endmodule
