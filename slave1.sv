module slave1_status (
  input  logic clk,
  input  logic reset_n,
  input  logic sclk,
  input  logic ss1,
  input  logic mosi,
  output logic miso1
);

  localparam logic [7:0] STATUS_VAL = 8'h55; // 0101_0101

  logic [7:0] tx_shift;
  logic [3:0] bit_cnt;
  logic       sclk_d;

  wire sclk_fall = sclk_d && (~sclk);

  always_ff @(posedge clk) begin
    if (!reset_n) begin
      sclk_d   <= 1'b0;
      tx_shift <= STATUS_VAL;
      bit_cnt  <= 4'd0;
    end else begin
      sclk_d <= sclk;

      if (ss1) begin
        tx_shift <= STATUS_VAL;
        bit_cnt  <= 4'd0;
      end else if (sclk_fall) begin
        if (bit_cnt < 4'd7) begin
          tx_shift <= tx_shift << 1;
        end
        if (bit_cnt < 4'd8) begin
          bit_cnt <= bit_cnt + 4'd1;
        end
      end
    end
  end

  assign miso1 = (!ss1 && (bit_cnt < 4'd8)) ? tx_shift[7] : 1'b0;

endmodule
