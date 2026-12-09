`timescale 1ns/1ps

module tb_spi_top;

  logic       clk;
  logic       reset_n;
  logic       start;
  logic       slave_sel;
  logic [7:0] tx_data;

  logic       sclk;
  logic       mosi;
  logic       ss0;
  logic       ss1;
  logic       miso1;
  logic       busy;
  logic       done;
  logic [7:0] rx_data;

  spi_top dut (
    .clk       (clk),
    .reset_n   (reset_n),
    .start     (start),
    .slave_sel (slave_sel),
    .tx_data   (tx_data),
    .sclk      (sclk),
    .mosi      (mosi),
    .ss0       (ss0),
    .ss1       (ss1),
    .miso1     (miso1),
    .busy      (busy),
    .done      (done),
    .rx_data   (rx_data)
  );

  // 100 MHz system clock (10 ns period)
  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, tb_spi_top);
  end

  initial begin
    $monitor("t=%0t | sel=%b | ss0=%b | ss1=%b | tx=%h | mosi=%b | miso0=%b | miso1=%b | rx=%h",
             $time, slave_sel, ss0, ss1, tx_data, mosi, dut.miso0_w, miso1, rx_data);
  end

  task automatic send_byte(input logic sel, input logic [7:0] data_in);
    @(posedge clk);
    slave_sel = sel;
    tx_data   = data_in;
    start     = 1'b1;
    @(posedge clk);
    start     = 1'b0;
    wait (done == 1'b1);
    repeat (4) @(posedge clk);
  endtask

  initial begin
    reset_n   = 1'b0;
    start     = 1'b0;
    slave_sel = 1'b0;
    tx_data   = 8'h00;

    repeat (4) @(posedge clk);
    reset_n = 1'b1;
    repeat (2) @(posedge clk);

    // 1. Slave 0 (ROM): address 8'h05 -> expected 8'h05 ^ 8'hA5 = 8'hA0
    send_byte(1'b0, 8'h05);
    send_byte(1'b0, 8'h00);
    if (rx_data === 8'hA0) begin
      $display("PASS [1/4]: Slave 0 read addr 05 -> rx_data = %h", rx_data);
    end else begin
      $display("FAIL [1/4]: Slave 0 read addr 05 -> got %h, expected A0", rx_data);
    end

    // 2. Slave 1 (Status): expected 8'h55
    send_byte(1'b1, 8'h00);
    if (rx_data === 8'h55) begin
      $display("PASS [2/4]: Slave 1 read status -> rx_data = %h", rx_data);
    end else begin
      $display("FAIL [2/4]: Slave 1 read status -> got %h, expected 55", rx_data);
    end

    // 3. Slave 0 again (ROM): address 8'h0A -> expected 8'h0A ^ 8'hA5 = 8'hAF
    send_byte(1'b0, 8'h0A);
    send_byte(1'b0, 8'h00);
    if (rx_data === 8'hAF) begin
      $display("PASS [3/4]: Slave 0 read addr 0A -> rx_data = %h", rx_data);
    end else begin
      $display("FAIL [3/4]: Slave 0 read addr 0A -> got %h, expected AF", rx_data);
    end

    // 4. Slave 1 again (Status): expected 8'h55
    send_byte(1'b1, 8'h00);
    if (rx_data === 8'h55) begin
      $display("PASS [4/4]: Slave 1 read status again -> rx_data = %h", rx_data);
    end else begin
      $display("FAIL [4/4]: Slave 1 read status again -> got %h, expected 55", rx_data);
    end

    repeat (5) @(posedge clk);
    $finish;
  end

endmodule
