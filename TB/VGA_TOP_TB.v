//-----------------------------------------------------------------------------
//
// Title       : VGA_TOP_tb
// Design      : VGA_Project
// Author      : jenen200415@gmail.com
// Company     : makarov.org
//
//-----------------------------------------------------------------------------
//
// File        : VGA_TOP_TB.v
// Generated   : Thu Jun 11 17:56:11 2026
// From        : C:\My_Designs\VGA_Project\VGA_Project\src\TestBench\VGA_TOP_TB_settings.txt
// By          : tb_verilog.pl ver. ver 1.2s
//
//-----------------------------------------------------------------------------
//
// Description : 
//
//-----------------------------------------------------------------------------
import VGA_PKG::*;

timeunit 1ns;
timeprecision 1ps;

module VGA_TOP_tb;

//--------------------------------------------------
// External Signals
//--------------------------------------------------
logic SYS_CLOCK;
logic VGA_ARESET;
logic DISPLAY_LOAD;
logic F_PORCH_LOAD;
logic SYNC_P_LOAD;
logic B_PORCH_LOAD;

//--------------------------------------------------
// Internal Signals (Hierarchical References)
//--------------------------------------------------
logic [STATE_WIDTH-1:0]     P_STATE;
logic [STATE_WIDTH-1:0]     N_STATE;

logic INC_H;
logic INC_V;
logic SCLR_H;
logic SCLR_V;

logic [H_COUNTER_WIDTH-1:0] H_COUNT;
logic [V_COUNTER_WIDTH-1:0] V_COUNT;

logic H_EQ_800;
logic H_EQ_840;
logic H_EQ_968;
logic H_EQ_1056;

logic V_EQ_600;
logic V_EQ_601;
logic V_EQ_605;
logic V_EQ_628;

//--------------------------------------------------
// Unit Under Test
//--------------------------------------------------
VGA_TOP UUT (
    .SYS_CLOCK   (SYS_CLOCK),
    .VGA_ARESET  (VGA_ARESET),
    .DISPLAY_LOAD(DISPLAY_LOAD),
    .F_PORCH_LOAD(F_PORCH_LOAD),
    .SYNC_P_LOAD (SYNC_P_LOAD),
    .B_PORCH_LOAD(B_PORCH_LOAD)
);

//--------------------------------------------------
// Hierarchical References
//--------------------------------------------------
assign P_STATE   = VGA_TOP_tb.UUT.FSM.P_STATE;
assign N_STATE   = VGA_TOP_tb.UUT.FSM.N_STATE;

assign INC_H     = VGA_TOP_tb.UUT.FSM.INC_H;
assign INC_V     = VGA_TOP_tb.UUT.FSM.INC_V;
assign SCLR_H    = VGA_TOP_tb.UUT.FSM.SCLR_H;
assign SCLR_V    = VGA_TOP_tb.UUT.FSM.SCLR_V;

assign H_COUNT   = VGA_TOP_tb.UUT.DP.H_COUNT;
assign V_COUNT   = VGA_TOP_tb.UUT.DP.V_COUNT;

assign H_EQ_800  = VGA_TOP_tb.UUT.DP.H_EQ_800;
assign H_EQ_840  = VGA_TOP_tb.UUT.DP.H_EQ_840;
assign H_EQ_968  = VGA_TOP_tb.UUT.DP.H_EQ_968;
assign H_EQ_1056 = VGA_TOP_tb.UUT.DP.H_EQ_1056;

assign V_EQ_600  = VGA_TOP_tb.UUT.DP.V_EQ_600;
assign V_EQ_601  = VGA_TOP_tb.UUT.DP.V_EQ_601;
assign V_EQ_605  = VGA_TOP_tb.UUT.DP.V_EQ_605;
assign V_EQ_628  = VGA_TOP_tb.UUT.DP.V_EQ_628;

//--------------------------------------------------
// Clock Generator — 40MHz = 25ns period
// Active-HDL does not support const time reliably
// Use localparam instead
//--------------------------------------------------
localparam time CLOCK_PERIOD = 25ns;

initial
begin : CLOCK_GENERATOR
    SYS_CLOCK = 0;
    forever
    begin
        #(CLOCK_PERIOD/2);
        SYS_CLOCK = ~SYS_CLOCK;
    end
end : CLOCK_GENERATOR

//--------------------------------------------------
// Input Generator
//--------------------------------------------------
initial
begin : INPUT_GENERATOR
    $display("%0t : Generator Block Started", $time);
    VGA_ARESET = 1;
    repeat(4) @(posedge SYS_CLOCK);
    @(negedge SYS_CLOCK);
    VGA_ARESET = 0;
    $display("%0t : Reset Released", $time);
end : INPUT_GENERATOR

//--------------------------------------------------
// Simulation Control
// 1 frame = 1056 * 628 * 25ns = ~16.6ms
// 2 frames = ~33.2ms — use 40ms for margin
//--------------------------------------------------
localparam time RUN_TIME = 40000000ns;

initial
begin : SIMULATOR_CONTROL
    #RUN_TIME;
    $display("%0t : Simulation Finished", $time);
    $finish;
end : SIMULATOR_CONTROL

//--------------------------------------------------
// Frame Complete Detection
//--------------------------------------------------
always @(posedge SYS_CLOCK)
begin
    if (B_PORCH_LOAD && V_COUNT == 0)
        $display("%0t : *** FULL FRAME COMPLETE ***", $time);
end

//--------------------------------------------------
// SCLR_V Watcher
//--------------------------------------------------
always @(posedge SYS_CLOCK)
begin
    if (SCLR_V && !VGA_ARESET)
        $display("%0t : *** SCLR_V HIGH — V_COUNT = %0d | H_COUNT = %0d",
                 $time, V_COUNT, H_COUNT);
end

//--------------------------------------------------
// SCLR_H Watcher
//--------------------------------------------------
always @(posedge SYS_CLOCK)
begin
    if (SCLR_H && !VGA_ARESET)
        $display("%0t : SCLR_H HIGH — V_COUNT = %0d | H_COUNT = %0d",
                 $time, V_COUNT, H_COUNT);
end

//--------------------------------------------------
// Monitoring
//--------------------------------------------------
initial
begin
    $monitor(
        "T=%0t | PS=%0d NS=%0d | H=%0d V=%0d | INC_H=%b INC_V=%b | SCLR_H=%b SCLR_V=%b | DL=%b FP=%b SP=%b BP=%b",
        $time,
        P_STATE,
        N_STATE,
        H_COUNT,
        V_COUNT,
        INC_H,
        INC_V,
        SCLR_H,
        SCLR_V,
        DISPLAY_LOAD,
        F_PORCH_LOAD,
        SYNC_P_LOAD,
        B_PORCH_LOAD
    );
end

endmodule
