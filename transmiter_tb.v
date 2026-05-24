module transmitter_tb ();
reg clk ,reset ,transmit ;
reg [7:0] TXDATA ;
wire TXD ,busy ;

transmitter dut (.clk(clk), .reset(reset), .transmit(transmit),
 .TXDATA(TXDATA), .TXD(TXD), .busy(busy));

initial begin 
clk = 0;
forever #5 clk = ~clk ;
end 

 initial begin
    $monitor("Time=%0t | clk=%b reset=%b transmit=%b TXDATA=%b TXD=%b busy=%b", 
              $time, clk, reset, transmit, TXDATA, TXD, busy);

    // Reset pulse
    reset = 1; transmit = 0; TXDATA = 0; #15;
    reset = 0; #10;

    // First transmission
    TXDATA = 8'b01110011;
    transmit = 1; #10;
    transmit = 0;

    // Wait for full transmission to finish
    wait (busy == 0); #20;

    // Second transmission
    TXDATA = 8'b00001111;
    transmit = 1; #10;
    transmit = 0;

    wait (busy == 0); #20;

    $stop;
 end

endmodule 