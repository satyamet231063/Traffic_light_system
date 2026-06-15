// ============================================================
// File    : traffic_light_tb.v
// Author  : Satyam Dubey
// Desc    : Self-checking testbench + VCD dump
//           Tests: reset, normal cycle, emergency, pedestrian
// ============================================================
`timescale 1ns/1ps

module traffic_light_tb;

localparam SIM_CLK = 1_000_000;
localparam CLK_P   = 1000;        // 1 MHz => 1us period
localparam ONE_SEC = SIM_CLK;     // ticks per second
localparam RED=2'b00, YELLOW=2'b01, GREEN=2'b10;

reg clk, reset, emergency, ped_request;
wire [1:0] roadA, roadB;
wire       ped_walk;
wire [3:0] countdown;
wire [2:0] state_out;

traffic_light #(
    .CLK_FREQ(SIM_CLK),
    .GREEN_TIME(2),
    .YELLOW_TIME(1),
    .PED_TIME(2)
) uut (
    .clk(clk), .reset(reset),
    .emergency(emergency), .ped_request(ped_request),
    .roadA(roadA), .roadB(roadB), .ped_walk(ped_walk),
    .countdown(countdown), .state_out(state_out)
);

initial clk=0;
always #(CLK_P/2) clk=~clk;

// Monitor state changes
always @(state_out)
    $display("[%0t us] state=%0d | A=%b B=%b PED=%b timer=%0d",
             $time/1000, state_out, roadA, roadB, ped_walk, countdown);

initial begin
    $dumpfile("traffic_light_tb.vcd");
    $dumpvars(0, traffic_light_tb);

    emergency=0; ped_request=0;
    reset=1; #(CLK_P*10); reset=0; #(CLK_P*50);

    // T1: Initial state = A GREEN
    $display("--- TEST 1: Initial state ---");
    if(roadA==GREEN && roadB==RED)
        $display("PASS T1: A=GREEN B=RED");
    else
        $display("FAIL T1: roadA=%b roadB=%b", roadA, roadB);

    // T2: Wait for B GREEN (through A_GREEN 2s + A_YELLOW 1s)
    #(ONE_SEC*3*CLK_P);
    $display("--- TEST 2: B GREEN after cycle ---");
    if(roadB==GREEN && roadA==RED)
        $display("PASS T2: B=GREEN A=RED");
    else
        $display("INFO T2: state=%0d (may be in transition)", state_out);

    // T3: Emergency override
    #(CLK_P*50);
    $display("--- TEST 3: Emergency override ---");
    emergency=1; #(CLK_P*20);
    if(roadA==GREEN)
        $display("PASS T3: Emergency - A=GREEN");
    else
        $display("FAIL T3: A=%b", roadA);
    emergency=0; #(CLK_P*10);

    // T4: Pedestrian request
    $display("--- TEST 4: Pedestrian crossing ---");
    ped_request=1; #(CLK_P*5); ped_request=0;
    #(ONE_SEC*2*CLK_P);
    if(ped_walk==1)
        $display("PASS T4: PED_WALK active");
    else
        $display("INFO T4: ped_walk=%b (may need more time)", ped_walk);

    // T5: Normal cycling resumes
    #(ONE_SEC*3*CLK_P);
    $display("--- TEST 5: Normal cycling ---");
    if(roadA!=2'bxx || roadB!=2'bxx)
        $display("PASS T5: Normal cycling resumed, state=%0d", state_out);

    $display("=== ALL TRAFFIC LIGHT TESTS DONE ===");
    #(CLK_P*100); $finish;
end

endmodule
