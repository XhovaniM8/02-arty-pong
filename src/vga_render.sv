`timescale 1ns / 1ps


// vga_render.sv
// Pixel mux: given the current scan position from vga_timing and the
// game object positions from pong_game, decides what color this pixel
// should be. Purely combinational — output must be valid within one
// pixel clock, no state held here.

module vga_render #(
    parameter int SCREEN_W = 1024,
    parameter int SCREEN_H = 768,
    parameter int PADDLE_W = 16,
    parameter int PADDLE_H = 128,
    parameter int BALL_SIZE = 16,
    parameter int PADDLE1_X = 32,
    parameter int PADDLE2_X = SCREEN_W - 32 - PADDLE_W,
    parameter int CENTER_LINE_W = 4,
    parameter int DASH_LEN = 20  // pixels on / pixels off for center line
) (
    input logic [10:0] hcount,
    input logic [ 9:0] vcount,
    input logic        video_active,

    input logic [10:0] ball_x,
    input logic [10:0] ball_y,
    input logic [10:0] paddle1_y,
    input logic [10:0] paddle2_y,

    output logic [3:0] r,
    output logic [3:0] g,
    output logic [3:0] b
);

  localparam int CENTER_X = (SCREEN_W - CENTER_LINE_W) / 2;

  logic in_ball, in_paddle1, in_paddle2, in_center_line;

  assign in_ball = (hcount >= ball_x) && (hcount < ball_x + BALL_SIZE) &&
                      (vcount >= ball_y) && (vcount < ball_y + BALL_SIZE);

  assign in_paddle1 = (hcount >= PADDLE1_X) && (hcount < PADDLE1_X + PADDLE_W) &&
                         (vcount >= paddle1_y) && (vcount < paddle1_y + PADDLE_H);

  assign in_paddle2 = (hcount >= PADDLE2_X) && (hcount < PADDLE2_X + PADDLE_W) &&
                         (vcount >= paddle2_y) && (vcount < paddle2_y + PADDLE_H);

  // Dashed center line: on for DASH_LEN rows, off for DASH_LEN rows, repeating.
  assign in_center_line = (hcount >= CENTER_X) && (hcount < CENTER_X + CENTER_LINE_W) &&
                             (vcount[$clog2(
      DASH_LEN*2
  )-1:0] < DASH_LEN);

  always_comb begin
    if (!video_active) begin
      // Outside the visible window — RGB must be driven to black,
      // sync generation (vga_timing) handles blanking timing itself.
      r = 4'h0;
      g = 4'h0;
      b = 4'h0;
    end else if (in_ball) begin
      r = 4'hF;
      g = 4'hF;
      b = 4'hF;  // white ball
    end else if (in_paddle1 || in_paddle2) begin
      r = 4'hF;
      g = 4'hF;
      b = 4'hF;  // white paddles
    end else if (in_center_line) begin
      r = 4'h6;
      g = 4'h6;
      b = 4'h6;  // dim gray dashed line
    end else begin
      r = 4'h0;
      g = 4'h0;
      b = 4'h0;  // black background
    end
  end

endmodule
