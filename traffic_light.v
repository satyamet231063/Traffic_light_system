// ============================================================
// Project : Traffic Light Controller with Priority System
// File    : traffic_light.v
// Author  : Satyam Dubey | Nexys A7 | Verilog-2001
// Desc    : 6-state FSM — A_Green, A_Yellow, B_Green,
//           B_Yellow, Pedestrian, Emergency
//           Real 1-second timing from 50 MHz clock
// ============================================================
module traffic_light #(
    parameter CLK_FREQ    = 50_000_000,
    parameter GREEN_TIME  = 5,
    parameter YELLOW_TIME = 2,
    parameter PED_TIME    = 4
)(
    input            clk,
    input            reset,
    input            emergency,
    input            ped_request,
    output reg [1:0] roadA,
    output reg [1:0] roadB,
    output reg       ped_walk,
    output reg [3:0] countdown,
    output reg [2:0] state_out
);

localparam RED=2'b00, YELLOW=2'b01, GREEN=2'b10;
localparam S_A_GREEN=3'd0, S_A_YELLOW=3'd1, S_B_GREEN=3'd2,
           S_B_YELLOW=3'd3, S_PED=3'd4, S_EMERGENCY=3'd5;

reg [2:0] state;
reg [25:0] clk_cnt;
reg        sec_tick;
reg [5:0]  timer;
reg        ped_pending;

// 1 Hz tick generator
always @(posedge clk or posedge reset) begin
    if (reset) begin clk_cnt<=0; sec_tick<=0; end
    else if (clk_cnt==CLK_FREQ-1) begin clk_cnt<=0; sec_tick<=1; end
    else begin clk_cnt<=clk_cnt+1; sec_tick<=0; end
end

// Latch pedestrian request
always @(posedge clk or posedge reset) begin
    if (reset) ped_pending<=0;
    else if (ped_request) ped_pending<=1;
    else if (state==S_PED) ped_pending<=0;
end

// Compute next state (combinational function)
function [2:0] nxt;
    input [2:0] s;
    input emg, ped;
    begin
        case(s)
            S_A_GREEN  : nxt = emg ? S_EMERGENCY : S_A_YELLOW;
            S_A_YELLOW : nxt = ped ? S_PED : S_B_GREEN;
            S_B_GREEN  : nxt = emg ? S_B_YELLOW  : S_B_YELLOW;
            S_B_YELLOW : nxt = ped ? S_PED : S_A_GREEN;
            S_PED      : nxt = S_A_GREEN;
            S_EMERGENCY: nxt = emg ? S_EMERGENCY : S_A_GREEN;
            default    : nxt = S_A_GREEN;
        endcase
    end
endfunction

// Timer load
function [5:0] load_t;
    input [2:0] s;
    begin
        case(s)
            S_A_GREEN, S_B_GREEN, S_EMERGENCY : load_t = GREEN_TIME;
            S_A_YELLOW, S_B_YELLOW            : load_t = YELLOW_TIME;
            S_PED                             : load_t = PED_TIME;
            default                           : load_t = GREEN_TIME;
        endcase
    end
endfunction

// FSM sequential
always @(posedge clk or posedge reset) begin
    if (reset) begin
        state<=S_A_GREEN; timer<=GREEN_TIME;
    end else begin
        if (emergency && state!=S_EMERGENCY) begin
            state<=S_EMERGENCY; timer<=GREEN_TIME;
        end else if (sec_tick) begin
            if (timer>0) timer<=timer-1;
            else begin
                state<=nxt(state,emergency,ped_pending);
                timer<=load_t(nxt(state,emergency,ped_pending));
            end
        end
    end
end

// Output logic
always @(*) begin
    roadA=RED; roadB=RED; ped_walk=0;
    countdown=timer[3:0]; state_out=state;
    case(state)
        S_A_GREEN  : begin roadA=GREEN;  roadB=RED;    end
        S_A_YELLOW : begin roadA=YELLOW; roadB=RED;    end
        S_B_GREEN  : begin roadA=RED;    roadB=GREEN;  end
        S_B_YELLOW : begin roadA=RED;    roadB=YELLOW; end
        S_PED      : begin roadA=RED;    roadB=RED;    ped_walk=1; end
        S_EMERGENCY: begin roadA=GREEN;  roadB=RED;    end
        default    : begin roadA=RED;    roadB=RED;    end
    endcase
end

endmodule
