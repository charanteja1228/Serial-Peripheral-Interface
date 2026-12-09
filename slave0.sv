module rom (
  input  logic       clk,
  input  logic       reset_n,
  input  logic       sclk,
  input  logic       ss0,
  input  logic       mosi,
  output logic       miso0
);

  logic [7:0] mem [0:255];
  logic [7:0] rx_shift;
  logic [7:0] tx_shift;
  logic [2:0] bit_cnt;
  logic [7:0] addr;
  logic [3:0] tx_bit_cnt;
  logic       read_phase;
  logic       sclk_d;
  logic       ss0_d;

  wire sclk_rise = (~sclk_d) && sclk;
  wire sclk_fall = sclk_d && (~sclk);
  wire ss0_rise  = (~ss0_d) && ss0;

  initial begin
    for (int i = 0; i < 256; i += 1) begin
      mem[i] = i[7:0] ^ 8'hA5;
    end
  end

  always_ff @(posedge clk) begin
    if (!reset_n) begin
      sclk_d     <= 1'b0;
      ss0_d      <= 1'b1;
      rx_shift   <= 8'd0;
      tx_shift   <= 8'd0;
      bit_cnt    <= 3'd0;
      addr       <= 8'd0;
      tx_bit_cnt <= 4'd0;
      read_phase <= 1'b0;
    end else begin
      sclk_d <= sclk;
      ss0_d  <= ss0;

      if (ss0_rise) begin
        rx_shift <= 8'd0;
        bit_cnt  <= 3'd0;
      end else if (!ss0) begin
        // Sample MOSI on rising edge of SCLK (Mode 0)
        if (sclk_rise) begin
          rx_shift <= {rx_shift[6:0], mosi};
          if (bit_cnt == 3'd7) begin
            addr    <= {rx_shift[6:0], mosi};
            bit_cnt <= 3'd0;
          end else begin
            bit_cnt <= bit_cnt + 3'd1;
          end
        end

        // Load and shift MISO0 on falling edge of SCLK (Mode 0)
        if (sclk_fall) begin
          if (!read_phase && (bit_cnt == 3'd0) && (tx_bit_cnt == 4'd0)) begin
            read_phase <= 1'b1;
            tx_shift   <= mem[addr];
            tx_bit_cnt <= 4'd1;
          end else if (read_phase) begin
            if (tx_bit_cnt < 4'd8) begin
              tx_shift   <= tx_shift << 1;
              tx_bit_cnt <= tx_bit_cnt + 4'd1;
            end
            if (tx_bit_cnt == 4'd8) begin
              read_phase <= 1'b0;
              tx_bit_cnt <= 4'd0;
              tx_shift   <= 8'd0;
            end
          end
        end
      end
    end
  end

  assign miso0 = (!ss0 && read_phase) ? tx_shift[7] : 1'b0;

endmodule
