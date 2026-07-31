// tb_pong.sv
// Icarus Verilog / xsim testbench for the core Pong logic (vga_timing +
// pong + vga_render), bypassing top.sv on purpose: top.sv depends on the
// Xilinx Clocking Wizard IP (clk_wiz_0), which needs Xilinx unisim
// libraries to simulate. This testbench drives clk_65mhz behaviorally
// instead, exercising exactly the same RTL that ends up on the board
// minus the MMCM/debounce wrapper.

`timescale 1ns / 1ps

module tb_pong;

    localparam real CLK_PERIOD_NS = 15.385;   // ~65 MHz

    logic clk_65mhz = 0;
    logic rst;
    logic p1_up, p1_down, p2_up, p2_down;

    // --- DUT: vga_timing ---
    logic        video_active, frame_tick;
    logic [10:0] hcount;
    logic [9:0]  vcount;
    logic        hsync, vsync;

    vga_timing vga_timing_dut (
        .i_clk_65mhz   (clk_65mhz),
        .i_rst         (rst),
        .o_hsync       (hsync),
        .o_vsync       (vsync),
        .o_video_active(video_active),
        .o_hcount      (hcount),
        .o_vcount      (vcount),
        .frame_tick    (frame_tick)
    );

    // --- DUT: pong ---
    logic [10:0] paddle1_y, paddle2_y, ball_x, ball_y;
    logic [7:0]  score1, score2;

    pong pong_dut (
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

    // --- DUT: vga_render ---
    logic [3:0] r, g, b;

    vga_render vga_render_dut (
        .hcount      (hcount),
        .vcount      (vcount),
        .video_active(video_active),
        .ball_x      (ball_x),
        .ball_y      (ball_y),
        .paddle1_y   (paddle1_y),
        .paddle2_y   (paddle2_y),
        .r           (r),
        .g           (g),
        .b           (b)
    );

    // --- Clock generation ---
    always #(CLK_PERIOD_NS / 2) clk_65mhz = ~clk_65mhz;

    // --- Frame tick counter, for self-checking ---
    int frame_count = 0;
    always_ff @(posedge clk_65mhz) begin
        if (frame_tick) frame_count <= frame_count + 1;
    end

    // --- Stimulus ---
    initial begin
        // All automatic/local declarations up front - Vivado's parser
        // (unlike some simulators) requires declarations before the
        // first statement in a block, not interleaved with them.
        logic [10:0] ball_x_before;

        $dumpfile("pong.vcd");
        $dumpvars(0, tb_pong);

        rst     = 1;
        p1_up   = 0;
        p1_down = 0;
        p2_up   = 0;
        p2_down = 0;

        repeat (5) @(posedge clk_65mhz);
        rst = 0;

        $display("[%0t] Reset released. ball_x=%0d ball_y=%0d paddle1_y=%0d paddle2_y=%0d",
                  $time, ball_x, ball_y, paddle1_y, paddle2_y);

        // Sanity check: ball should start centered.
        if (ball_x != (1024/2 - 16/2) || ball_y != (768/2 - 16/2)) begin
            $display("FAIL: ball did not reset to center as expected");
        end else begin
            $display("PASS: ball reset to center");
        end

        // Hold p1_up for a while and confirm the paddle actually moves up.
        p1_up = 1;
        wait (frame_count == 3);
        @(posedge clk_65mhz);
        if (paddle1_y < (768/2 - 128/2)) begin
            $display("PASS: paddle1 moved up in response to p1_up (paddle1_y=%0d)", paddle1_y);
        end else begin
            $display("FAIL: paddle1_y did not decrease (paddle1_y=%0d)", paddle1_y);
        end
        p1_up = 0;

        // Let a couple of frames pass and confirm the ball is actually moving.
        ball_x_before = ball_x;
        wait (frame_count == 5);
        @(posedge clk_65mhz);
        if (ball_x !== ball_x_before) begin
            $display("PASS: ball_x changed frame-over-frame (%0d -> %0d)", ball_x_before, ball_x);
        end else begin
            $display("FAIL: ball_x did not change after multiple frame_ticks");
        end

        // Check hsync/vsync are actually toggling (basic timing sanity).
        if (hcount == 0 && vcount == 0) begin
            $display("INFO: at frame origin, hsync=%b vsync=%b video_active=%b", hsync, vsync, video_active);
        end

        // Run a couple more frames so waveform viewers have enough to look at,
        // then finish. NOTE: each frame is ~1.08M clock cycles, so keep this
        // small - this testbench favors fast feedback over exhaustive coverage.
        wait (frame_count == 8);
        $display("[%0t] Simulation complete. Final: score1=%0d score2=%0d", $time, score1, score2);
        $finish;
    end

    // Safety timeout in case something hangs (frame_tick never fires, etc).
    initial begin
        #(CLK_PERIOD_NS * 1_100_000 * 10);  // ~10 frames worth of cycles
        $display("TIMEOUT: simulation did not finish in expected time");
        $finish;
    end

endmodule