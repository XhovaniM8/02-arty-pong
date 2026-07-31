`timescale 1ns / 1ps

module pong #(
    parameter int SCREEN_W     = 1024,
    parameter int SCREEN_H     = 768,
    parameter int PADDLE_W     = 16,
    parameter int PADDLE_H     = 128,
    parameter int PADDLE_SPEED = 6,
    parameter int BALL_SIZE    = 16,
    parameter int BALL_SPEED   = 5,
    parameter int PADDLE1_X    = 32,
    parameter int PADDLE2_X    = SCREEN_W - 32 - PADDLE_W
) (
    input  logic         i_clk_65mhz,
    input  logic         i_rst,
    input  logic         i_frame_tick,
    input  logic         p1_up,
    input  logic         p1_down,
    input  logic         p2_up,
    input  logic         p2_down,
    output logic [10:0]  paddle1_y,
    output logic [10:0]  paddle2_y,
    output logic [10:0]  ball_x,
    output logic [10:0]  ball_y,
    output logic [ 7:0]  score1,
    output logic [ 7:0]  score2
);

  localparam int PADDLE_Y_MAX = SCREEN_H - PADDLE_H;
  localparam int BALL_X_MAX   = SCREEN_W - BALL_SIZE;
  localparam int BALL_Y_MAX   = SCREEN_H - BALL_SIZE;

  logic signed [6:0] ball_dx, ball_dy;
  logic serve_dir;

  function automatic logic [10:0] clamp_paddle(input logic signed [11:0] val);
    if (val < 0) clamp_paddle = 11'd0;
    else if (val > PADDLE_Y_MAX) clamp_paddle = PADDLE_Y_MAX[10:0];
    else clamp_paddle = val[10:0];
  endfunction

  task automatic reset_ball(input logic dir_right);
    ball_x  <= (SCREEN_W / 2) - (BALL_SIZE / 2);
    ball_y  <= (SCREEN_H / 2) - (BALL_SIZE / 2);
    ball_dx <= dir_right ? BALL_SPEED[6:0] : -BALL_SPEED[6:0];
    ball_dy <= serve_dir ? BALL_SPEED[6:0] : -BALL_SPEED[6:0];
  endtask

  always_ff @(posedge i_clk_65mhz or posedge i_rst) begin
    if (i_rst) begin
      paddle1_y <= (SCREEN_H / 2) - (PADDLE_H / 2);
      paddle2_y <= (SCREEN_H / 2) - (PADDLE_H / 2);
      score1    <= 8'd0;
      score2    <= 8'd0;
      serve_dir <= 1'd0;
      reset_ball(1'b1);
    end else if (i_frame_tick) begin
      // --- Paddle movement ---
      if (p1_up && !p1_down)
        paddle1_y <= clamp_paddle(signed'({1'b0, paddle1_y}) - PADDLE_SPEED);
      else if (p1_down && !p1_up)
        paddle1_y <= clamp_paddle(signed'({1'b0, paddle1_y}) + PADDLE_SPEED);

      if (p2_up && !p2_down)
        paddle2_y <= clamp_paddle(signed'({1'b0, paddle2_y}) - PADDLE_SPEED);
      else if (p2_down && !p2_up)
        paddle2_y <= clamp_paddle(signed'({1'b0, paddle2_y}) + PADDLE_SPEED);

      // --- Ball Movement + Collision ---
      begin
        automatic logic signed [11:0] next_x = signed'({1'b0, ball_x}) + ball_dx;
        automatic logic signed [11:0] next_y = signed'({1'b0, ball_y}) + ball_dy;
        automatic logic hit_p1, hit_p2;

        // Vertical wall bounce
        if (next_y <= 0) begin
          next_y = 0;
          ball_dy <= -ball_dy;
        end else if (next_y >= BALL_Y_MAX) begin
          next_y = BALL_Y_MAX;
          ball_dy <= -ball_dy;
        end

        // Paddle collision - ball's leading edge against each paddle's rect
        hit_p1 = (next_x <= PADDLE1_X + PADDLE_W) &&
                 (ball_x  >  PADDLE1_X) &&
                 (ball_y + BALL_SIZE > paddle1_y) &&
                 (ball_y < paddle1_y + PADDLE_H) &&
                 (ball_dx < 0);

        hit_p2 = (next_x + BALL_SIZE >= PADDLE2_X) &&
                 (ball_x + BALL_SIZE < PADDLE2_X + PADDLE_W) &&
                 (ball_y + BALL_SIZE > paddle2_y) &&
                 (ball_y < paddle2_y + PADDLE_H) &&
                 (ball_dx > 0);

        if (hit_p1) begin
          ball_dx <= -ball_dx;
          next_x = PADDLE1_X + PADDLE_W;
        end else if (hit_p2) begin
          ball_dx <= -ball_dx;
          next_x = PADDLE2_X - BALL_SIZE;
        end

        // Scoring
        if (next_x < 0) begin
          score2    <= score2 + 1'b1;
          serve_dir <= ~serve_dir;
          reset_ball(1'b1);
        end else if (next_x > BALL_X_MAX) begin
          score1    <= score1 + 1'b1;
          serve_dir <= ~serve_dir;
          reset_ball(1'b0);
        end else begin
          ball_x <= next_x[10:0];
          ball_y <= next_y[10:0];
        end
      end
    end
  end

endmodule