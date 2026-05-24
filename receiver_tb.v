`timescale 1ns/1ps

module receiver_tb;

  reg clk;
  reg reset;
  reg RXD;
  wire [7:0] RXDATA;
  wire valid_rx;
  wire parity_error;
  wire stop_error;

  // Clock generation
  always #10 clk = ~clk;  // 50 MHz clock

  // Instantiate UART Receiver
  receiver DUT (
    .clk(clk),
    .reset(reset),
    .RXD(RXD),
    .RXDATA(RXDATA),
    .valid_rx(valid_rx),
    .parity_error(parity_error),
    .stop_error(stop_error)
  );

  // Task to send UART frame: start + 8 data + parity + stop
  task send_uart_frame(input [7:0] data);
    integer i;
    reg parity_bit;
    begin
      parity_bit = ^data;  // even parity

      // Start bit (LOW)
      RXD = 1'b0;
      #(5200 * 20);  // 5200 clk cycles * 20ns = 104us

      // Data bits (LSB first)
      for (i = 0; i < 8; i = i + 1) begin
        RXD = data[i];
        #(5200 * 20);
      end

      // Parity bit
      RXD = parity_bit;
      #(5200 * 20);

      // Stop bit (HIGH)
      RXD = 1'b1;
      #(5200 * 20);
    end
  endtask

  initial begin
    $display("Starting UART RX testbench...");
    clk = 0;
    reset = 1;
    RXD = 1;

    #100;
    reset = 0;

    #10000;

    send_uart_frame(8'b10101010);  // Send a test byte

    #2000000;

    $stop;
  end

endmodule

