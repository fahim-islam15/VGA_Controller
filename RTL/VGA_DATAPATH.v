//-----------------------------------------------------------------------------
//
// Title       : VGA_DATAPATH
// Design      : VGA_Project
// Author      : jenen200415@gmail.com
// Company     : makarov.org
//
//-----------------------------------------------------------------------------
//
// File        : c:\My_Designs\VGA_Project\VGA_Project\src\VGA_DATAPATH.v
// Generated   : Thu Jun 11 17:45:18 2026
// From        : interface description file
// By          : Itf2Vhdl ver. 1.22
//
//-----------------------------------------------------------------------------
//
// Description : 
//
//-----------------------------------------------------------------------------
import VGA_PKG::*;

module VGA_DP (

    input logic SYS_CLOCK,
    input logic VGA_ARESET,

    input logic INC_H,
    input logic INC_V,
    input logic SCLR_H,
    input logic SCLR_V,

    output logic H_EQ_800,
    output logic H_EQ_840,
    output logic H_EQ_968,
    output logic H_EQ_1056,

    output logic V_EQ_600,
    output logic V_EQ_601,
    output logic V_EQ_605,
    output logic V_EQ_628

);

    //----------------------------------------
    // Counters
    //----------------------------------------
    logic [H_COUNTER_WIDTH-1:0] H_COUNT;   // 11 bits — max 2047, counts to 1056
    logic [V_COUNTER_WIDTH-1:0] V_COUNT;   // 10 bits — max 1023, counts to 628

    //----------------------------------------
    // Horizontal Counter
    //----------------------------------------
    always_ff @(posedge SYS_CLOCK or posedge VGA_ARESET)
    begin
        if (VGA_ARESET)
            H_COUNT <= '0;
        else if (SCLR_H)
            H_COUNT <= '0;
        else if (INC_H)
            H_COUNT <= H_COUNT + 1'b1;
    end

    //----------------------------------------
    // Vertical Counter
    //----------------------------------------
    always_ff @(posedge SYS_CLOCK or posedge VGA_ARESET)
    begin
        if (VGA_ARESET)
            V_COUNT <= '0;
        else if (SCLR_V)
            V_COUNT <= '0;
        else if (INC_V)
            V_COUNT <= V_COUNT + 1'b1;
    end

    //----------------------------------------
    // Comparators
    //----------------------------------------
    assign H_EQ_800  = (H_COUNT == 11'd800);
    assign H_EQ_840  = (H_COUNT == 11'd840);
    assign H_EQ_968  = (H_COUNT == 11'd968);
    assign H_EQ_1056 = (H_COUNT == 11'd1056);

    assign V_EQ_600  = (V_COUNT == 10'd600);
    assign V_EQ_601  = (V_COUNT == 10'd601);
    assign V_EQ_605  = (V_COUNT == 10'd605);
    assign V_EQ_628  = (V_COUNT == 10'd628);

endmodule : VGA_DP