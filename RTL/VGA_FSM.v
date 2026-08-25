//-----------------------------------------------------------------------------
//
// Title       : VGA_FSM
// Design      : VGA_Project
// Author      : jenen200415@gmail.com
// Company     : makarov.org
//
//-----------------------------------------------------------------------------
//
// File        : c:\My_Designs\VGA_Project\VGA_Project\src\VGA_FSM.v
// Generated   : Thu Jun 11 16:20:58 2026
// From        : interface description file
// By          : Itf2Vhdl ver. 1.22
//
//-----------------------------------------------------------------------------
//
// Description : 
//
//-----------------------------------------------------------------------------

import VGA_PKG::*;

module VGA_FSM (

    input logic SYS_CLOCK,
    input logic FSM_ARESET,

    input logic H_EQ_800,
    input logic H_EQ_840,
    input logic H_EQ_968,
    input logic H_EQ_1056,

    input logic V_EQ_600,
    input logic V_EQ_601,
    input logic V_EQ_605,
    input logic V_EQ_628,

    output logic INC_H,
    output logic INC_V,
    output logic SCLR_H,
    output logic SCLR_V,

    output logic DISPLAY_LOAD,
    output logic F_PORCH_LOAD,
    output logic SYNC_P_LOAD,
    output logic B_PORCH_LOAD

);

//====================================================
// State Variables
//====================================================

logic [STATE_WIDTH-1:0] P_STATE, N_STATE;

//====================================================
// NEXT STATE LOGIC
//====================================================

always_comb begin : NEXT_STATE_LOGIC

    N_STATE = P_STATE;

    case (P_STATE)

        // Reset, SCLR
        5'b00000:
            N_STATE = 5'b00001;

        // H Display
        5'b00001: begin
            if (H_EQ_800)
                N_STATE = 5'b00010;
            else
                N_STATE = 5'b00001;
        end

        // Display Load
        5'b00010:
            N_STATE = 5'b00011;

        // H Front Porch
        5'b00011: begin
            if (H_EQ_840)
                N_STATE = 5'b00100;
            else
                N_STATE = 5'b00011;
        end

        // F_Porch Load
        5'b00100:
            N_STATE = 5'b00101;

        // H Sync Pulse
        5'b00101: begin
            if (H_EQ_968)
                N_STATE = 5'b00110;
            else
                N_STATE = 5'b00101;
        end

        // Sync_P Load
        5'b00110:
            N_STATE = 5'b00111;

        // H Back Porch
        5'b00111: begin
            if (H_EQ_1056)
                N_STATE = 5'b01000;
            else
                N_STATE = 5'b00111;
        end

        // B_Porch Load
        5'b01000:
            N_STATE = 5'b01001;

        //================================================
        // Vertical Display Region
        //================================================

        5'b01001: begin
            if (V_EQ_600)
                N_STATE = 5'b01010;
            else
                N_STATE = 5'b00001;
        end

        // Display Load
        5'b01010:
            N_STATE = 5'b01011;

        //================================================
        // Vertical Front Porch Region
        //================================================

        5'b01011: begin
            if (V_EQ_601)
                N_STATE = 5'b01100;
            else
                N_STATE = 5'b00001;
        end

        // F_Porch Load
        5'b01100:
            N_STATE = 5'b01101;

        //================================================
        // Vertical Sync Pulse Region
        //================================================

        5'b01101: begin
            if (V_EQ_605)
                N_STATE = 5'b01110;
            else
                N_STATE = 5'b00001;
        end

        // Sync_P Load
        5'b01110:
            N_STATE = 5'b01111;

        //================================================
        // Vertical Back Porch Region
        //================================================

        5'b01111: begin
            if (V_EQ_628)
                N_STATE = 5'b10000;
            else
                N_STATE = 5'b00001;
        end

        // B_Porch Load
        5'b10000:
            N_STATE = 5'b00000;

        default:
            N_STATE = 5'b00000;

    endcase

end : NEXT_STATE_LOGIC

//====================================================
// OUTPUT LOGIC
//====================================================

always_comb begin : OUTPUT_LOGIC

    // Default Values
    INC_H        = 0;
    INC_V        = 0;
    SCLR_H       = 0;
    SCLR_V       = 0;

    DISPLAY_LOAD = 0;
    F_PORCH_LOAD = 0;
    SYNC_P_LOAD  = 0;
    B_PORCH_LOAD = 0;

    case (P_STATE)

        // Reset, SCLR
        5'b00000: begin
            SCLR_H = 1;
            SCLR_V = 1;
        end

        // H Display
        5'b00001: begin
            INC_H = 1;
        end

        // Display Load
        5'b00010: begin
            DISPLAY_LOAD = 1;
        end

        // H Front Porch
        5'b00011: begin
            INC_H = 1;
        end

        // F_Porch Load
        5'b00100: begin
            F_PORCH_LOAD = 1;
        end

        // H Sync Pulse
        5'b00101: begin
            INC_H = 1;
        end

        // Sync_P Load
        5'b00110: begin
            SYNC_P_LOAD = 1;
        end

        // H Back Porch
        5'b00111: begin
            INC_H = 1;
        end

        // B_Porch Load
        5'b01000: begin
            B_PORCH_LOAD = 1;
            INC_V        = 1;
            SCLR_H       = 1;
        end

        // Vertical Display Check
        5'b01001: begin
        end

        // Display Load
        5'b01010: begin
            DISPLAY_LOAD = 1;
        end

        // Vertical Front Porch Check
        5'b01011: begin
        end

        // F_Porch Load
        5'b01100: begin
            F_PORCH_LOAD = 1;
        end

        // Vertical Sync Check
        5'b01101: begin
        end

        // Sync_P Load
        5'b01110: begin
            SYNC_P_LOAD = 1;
        end

        // Vertical Back Porch Check
        5'b01111: begin
        end

        // B_Porch Load
        5'b10000: begin
            B_PORCH_LOAD = 1;
            SCLR_V       = 1;
        end

        default:;

    endcase

end : OUTPUT_LOGIC

//====================================================
// PRESENT STATE REGISTER
//====================================================

always_ff @(posedge SYS_CLOCK or posedge FSM_ARESET)
begin : PRESENT_STATE_REGISTER

    if (FSM_ARESET)
        P_STATE <= 5'b00000;
    else
        P_STATE <= N_STATE;

end : PRESENT_STATE_REGISTER

endmodule : VGA_FSM