`timescale 1ns / 1ps

// vga_timing.sv
// VGA timing generator for 1024x768 @ 60Hz.
// Expects a 65 MHz pixel clock input.

module vga_timing (
    input  logic        i_clk_65mhz,
    input  logic        i_rst,

    output logic        o_hsync,
    output logic        o_vsync,
    output logic        o_video_active,
    output logic [10:0] o_hcount,   // 0..1343
    output logic [9:0]  o_vcount,   // 0..805
    output logic        frame_tick
);

    // --- Horizontal Timing ---
    localparam int H_VISIBLE = 1024;
    localparam int H_FRONT   = 24;
    localparam int H_SYNC    = 136;
    localparam int H_BACK    = 160;
    localparam int H_TOTAL   = H_VISIBLE + H_FRONT + H_SYNC + H_BACK;

    // --- Vertical Timing ---
    localparam int V_VISIBLE = 768;
    localparam int V_FRONT   = 3;
    localparam int V_SYNC    = 6;
    localparam int V_BACK    = 29;
    localparam int V_TOTAL   = V_VISIBLE + V_FRONT + V_SYNC + V_BACK;

    always_ff @(posedge i_clk_65mhz or posedge i_rst) begin
        if (i_rst) begin
            o_hcount <= '0;
            o_vcount <= '0;
        end else begin
            if (o_hcount == H_TOTAL - 1) begin
                o_hcount <= '0;
                if (o_vcount == V_TOTAL - 1)
                    o_vcount <= '0;
                else
                    o_vcount <= o_vcount + 1'b1;
            end else begin
                o_hcount <= o_hcount + 1'b1;
            end
        end
    end

    always_comb begin
        o_hsync = ~((o_hcount >= H_VISIBLE + H_FRONT) &&
                    (o_hcount <  H_VISIBLE + H_FRONT + H_SYNC));
        o_vsync = ~((o_vcount >= V_VISIBLE + V_FRONT) &&
                    (o_vcount <  V_VISIBLE + V_FRONT + V_SYNC));
    end

    assign o_video_active = (o_hcount < H_VISIBLE) && (o_vcount < V_VISIBLE);
    assign frame_tick = (o_hcount == H_VISIBLE - 1) && (o_vcount == V_VISIBLE - 1);

endmodule // vga_timing