`timescale 1ns / 1ps

// top.sv
// Top-level for VGA Pong on the Arty Z7-10 + Digilent Pmod VGA.

module top (
    input logic       clk,  // 125 MHz board clock
    input logic [3:0] btn,  // btn[0]=reset, btn[1]=p1_up, btn[2]=p1_down, btn[3]=spare
    input logic [1:0] sw,   // sw[0]=p2_up, sw[1]=p2_down

    output logic [3:0] vga_r,
    output logic [3:0] vga_g,
    output logic [3:0] vga_b,
    output logic       vga_hs,
    output logic       vga_vs
);

  // --- Clocking ---
  logic clk_65mhz;
  logic mmcm_locked;

  clk_wiz_0 clk_wiz_inst (
      .clk_in1 (clk),
      .clk_out1(clk_65mhz),
      .reset   (1'b0),
      .locked  (mmcm_locked)
  );

  // --- Reset: debounce btn[0], then hold reset until the MMCM locks ---
  logic btn0_debounced;
  logic rst;

  btn_debounce btn0_db (
      .clk    (clk_65mhz),
      .btn_in (btn[0]),
      .btn_out(btn0_debounced)
  );

  assign rst = btn0_debounced || !mmcm_locked;

  // --- Button/switch inputs: debounce buttons, sync switches ---
  logic p1_up, p1_down, p2_up_sync0, p2_up, p2_down_sync0, p2_down;

  btn_debounce btn1_db (
      .clk(clk_65mhz),
      .btn_in(btn[1]),
      .btn_out(p1_up)
  );
  btn_debounce btn2_db (
      .clk(clk_65mhz),
      .btn_in(btn[2]),
      .btn_out(p1_down)
  );

  // Switches don't bounce mechanically - a simple 2-flop sync is enough.
  always_ff @(posedge clk_65mhz) begin
    p2_up_sync0   <= sw[0];
    p2_up         <= p2_up_sync0;
    p2_down_sync0 <= sw[1];
    p2_down       <= p2_down_sync0;
  end

  // --- VGA timing ---
  logic video_active, frame_tick;
  logic [10:0] hcount;
  logic [ 9:0] vcount;

  vga_timing vga_timing_inst (
      .i_clk_65mhz   (clk_65mhz),
      .i_rst         (rst),
      .o_hsync       (vga_hs),
      .o_vsync       (vga_vs),
      .o_video_active(video_active),
      .o_hcount      (hcount),
      .o_vcount      (vcount),
      .frame_tick    (frame_tick)
  );

  // --- Game logic ---
  logic [10:0] paddle1_y, paddle2_y, ball_x, ball_y;
  logic [7:0] score1, score2;  // reserved for a future 7-seg/on-screen score display

  pong pong_inst (
      .i_clk_65mhz (clk_65mhz),
      .i_rst       (rst),
      .i_frame_tick(frame_tick),
      .p1_up       (p1_up),
      .p1_down     (p1_down),
      .p2_up       (p2_up),
      .p2_down     (p2_down),
      .paddle1_y   (paddle1_y),
      .paddle2_y   (paddle2_y),
      .ball_x      (ball_x),
      .ball_y      (ball_y),
      .score1      (score1),
      .score2      (score2)
  );

  // --- Pixel rendering ---
  vga_render vga_render_inst (
      .hcount      (hcount),
      .vcount      (vcount),
      .video_active(video_active),
      .ball_x      (ball_x),
      .ball_y      (ball_y),
      .paddle1_y   (paddle1_y),
      .paddle2_y   (paddle2_y),
      .r           (vga_r),
      .g           (vga_g),
      .b           (vga_b)
  );

endmodule