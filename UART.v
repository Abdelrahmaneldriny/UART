
module uart_top (
    input  clk,
    input  reset,

    input  transmit,
    input  [7:0] TXDATA,
    output TXD,
    output busy,

    output [7:0] RXDATA,
    output valid_rx,
    output parity_error,
    output stop_error
);

  wire baud_tick;
  wire sampling_tick;

  // Instantiate baud rate 
  baud_rate #(
    .BAUD_DIVISOR(5208),
    .SAMPLE_DIVISOR(326)
  ) baud_gen (
    .clk(clk),
    .reset(reset),
    .baud_tick(baud_tick),
    .sampling_tick(sampling_tick)
  );

  // Instantiate transmitter
  transmitter tx (
    .clk(baud_tick),     
    .reset(reset),
    .transmit(transmit),
    .TXDATA(TXDATA),
    .TXD(TXD),
    .busy(busy)
  );

  // Instantiate receiver
  receiver rx (
    .clk(sampling_tick),  
    .reset(reset),
    .RXD(TXD),
    .RXDATA(RXDATA),
    .valid_rx(valid_rx),
    .parity_error(parity_error),
    .stop_error(stop_error)
  );

endmodule
