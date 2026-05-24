

module uart_top_tb;

  parameter CLK_PERIOD = 20;  // 50 MHz

  reg clk;
  reg reset;
  reg transmit;
  reg [7:0] TXDATA;
  wire TXD;
  wire busy;

  wire [7:0] RXDATA;
  wire valid_rx;
  wire parity_error;
  wire stop_error;

  // Instantiate DUT
  uart_top uut (
    .clk(clk),
    .reset(reset),
    .transmit(transmit),
    .TXDATA(TXDATA),
    .TXD(TXD),
    .busy(busy),
    .RXDATA(RXDATA),
    .valid_rx(valid_rx),
    .parity_error(parity_error),
    .stop_error(stop_error)
  );

  // Clock generation
  initial begin
    clk = 0;
    forever #(CLK_PERIOD/2) clk = ~clk;
  end

  initial begin
    // Init
    reset = 1;
    transmit = 0;
    TXDATA = 8'd0;

    #100;
    reset = 0;

    #100;
    TXDATA = 8'b10100101;
    transmit = 1;
    #(10 * CLK_PERIOD);
    transmit = 0;

    wait (busy == 1);
    wait (busy == 0);

    wait (valid_rx == 1);

    $display("TXDATA sent     = %b", TXDATA);
    $display("RXDATA received = %b", RXDATA);

    if (RXDATA == 8'b10100101)
      $display("? TEST PASSED: RXDATA = %b", RXDATA);
    else
      $display("? TEST FAILED: RXDATA = %b", RXDATA);

    if (parity_error)
      $display("? Parity Error detected");
    if (stop_error)
      $display("? Stop Bit Error detected");

    #1000;
    $stop;
  end

endmodule
