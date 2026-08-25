//-----------------------------------------------------------------------------
//
// Title       : VGA_TOP
// Design      : VGA_Project
// Author      : jenen200415@gmail.com
// Company     : makarov.org
//
//-----------------------------------------------------------------------------
//
// File        : c:\My_Designs\VGA_Project\VGA_Project\src\VGA_TOP.v
// Generated   : Thu Jun 11 17:46:10 2026
// From        : interface description file
// By          : Itf2Vhdl ver. 1.22
//
//-----------------------------------------------------------------------------
//
// Description : 
//
//-----------------------------------------------------------------------------
import VGA_PKG::*;

extern module VGA_TOP (

    input logic SYS_CLOCK,
    input logic VGA_ARESET,

    output logic DISPLAY_LOAD,
    output logic F_PORCH_LOAD,
    output logic SYNC_P_LOAD,
    output logic B_PORCH_LOAD

);

module VGA_TOP (.*);

    //----------------------------------------
    // Internal Signals
    //----------------------------------------

    var logic INC_H;
    var logic INC_V;

    var logic SCLR_H;
    var logic SCLR_V;

    var logic H_EQ_800;
    var logic H_EQ_840;
    var logic H_EQ_968;
    var logic H_EQ_1056;

    var logic V_EQ_600;
    var logic V_EQ_601;
    var logic V_EQ_605;
    var logic V_EQ_628;

    //----------------------------------------
    // FSM
    //----------------------------------------

    VGA_FSM FSM (
        .SYS_CLOCK   (SYS_CLOCK),
        .FSM_ARESET  (VGA_ARESET),

        .H_EQ_800    (H_EQ_800),
        .H_EQ_840    (H_EQ_840),
        .H_EQ_968    (H_EQ_968),
        .H_EQ_1056   (H_EQ_1056),

        .V_EQ_600    (V_EQ_600),
        .V_EQ_601    (V_EQ_601),
        .V_EQ_605    (V_EQ_605),
        .V_EQ_628    (V_EQ_628),

        .INC_H       (INC_H),
        .INC_V       (INC_V),

        .SCLR_H      (SCLR_H),
        .SCLR_V      (SCLR_V),

        .DISPLAY_LOAD(DISPLAY_LOAD),
        .F_PORCH_LOAD(F_PORCH_LOAD),
        .SYNC_P_LOAD (SYNC_P_LOAD),
        .B_PORCH_LOAD(B_PORCH_LOAD)
    );

    //----------------------------------------
    // Datapath
    //----------------------------------------

    VGA_DP DP (
        .SYS_CLOCK   (SYS_CLOCK),
        .VGA_ARESET  (VGA_ARESET),

        .INC_H       (INC_H),
        .INC_V       (INC_V),

        .SCLR_H      (SCLR_H),
        .SCLR_V      (SCLR_V),

        .H_EQ_800    (H_EQ_800),
        .H_EQ_840    (H_EQ_840),
        .H_EQ_968    (H_EQ_968),
        .H_EQ_1056   (H_EQ_1056),

        .V_EQ_600    (V_EQ_600),
        .V_EQ_601    (V_EQ_601),
        .V_EQ_605    (V_EQ_605),
        .V_EQ_628    (V_EQ_628)
    );

endmodule : VGA_TOP