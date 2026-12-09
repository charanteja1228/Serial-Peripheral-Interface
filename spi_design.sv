module spi_top (
  input  logic       clk,
  input  logic       reset_n,
  input  logic       start,
  input  logic       slave_sel,
  input  logic [7:0] tx_data,
  output logic       sclk,
  output logic       mosi,
  output logic       ss0,
  output logic       ss1,
  output logic       miso1,
  output logic       busy,
  output logic       done,
  output logic [7:0] rx_data
);

  logic miso0_w;
  logic miso1_w;

  spi_master u_master (
    .clk       (clk),
    .reset_n   (reset_n),
    .start     (start),
    .slave_sel (slave_sel),
    .tx_data   (tx_data),
    .miso0     (miso0_w),
    .miso1     (miso1_w),
    .sclk      (sclk),
    .mosi      (mosi),
    .ss0       (ss0),
    .ss1       (ss1),
    .busy      (busy),
    .done      (done),
    .rx_data   (rx_data)
  );

  rom u_rom (
    .clk     (clk),
    .reset_n (reset_n),
    .sclk    (sclk),
    .ss0     (ss0),
    .mosi    (mosi),
    .miso0   (miso0_w)
  );

  slave1_status u_slave1 (
    .clk     (clk),
    .reset_n (reset_n),
    .sclk    (sclk),
    .ss1     (ss1),
    .mosi    (mosi),
    .miso1   (miso1_w)
  );

  assign miso1 = miso1_w;

endmodule
