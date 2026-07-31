// btn_debounce.sv
// 2-flop synchronizer + counter-based debounce for a single button input.
// Use one instance per physical button. Not needed for switches (no
// mechanical bounce), just 2-flop sync those directly in top.sv.

module btn_debounce #(
    parameter int DEBOUNCE_TICKS = 650_000  // ~10ms at 65MHz; tune to taste
) (
    input  logic clk,
    input  logic btn_in,
    output logic btn_out
);

  logic sync0, sync1;
  logic [$clog2(DEBOUNCE_TICKS+1)-1:0] counter;
  logic stable_state;

  // Stage 1: 2-flop synchronizer — button is an async external signal.
  always_ff @(posedge clk) begin
    sync0 <= btn_in;
    sync1 <= sync0;
  end

  // Stage 2: debounce — only accept a new state once it's held steady
  // for DEBOUNCE_TICKS clock cycles.
  always_ff @(posedge clk) begin
    if (sync1 == stable_state) begin
      counter <= '0;
    end else begin
      counter <= counter + 1'b1;
      if (counter == DEBOUNCE_TICKS - 1) begin
        stable_state <= sync1;
        counter      <= '0;
      end
    end
  end

  assign btn_out = stable_state;

endmodule
