
module baud_rate #(
    parameter BAUD_DIVISOR   = 5208,  
    parameter SAMPLE_DIVISOR = 326    
)(
    input  wire clk,
    input  wire reset,

    output reg baud_tick,        
    output reg sampling_tick     
);

  reg [12:0] baud_cnt;
  reg [12:0] sample_cnt;

  // Baud tick generator
  always @(posedge clk or posedge reset) begin
    if (reset) begin
      baud_cnt   <= 13'd0;
      baud_tick  <= 1'b0;
    end else begin
      if (baud_cnt == BAUD_DIVISOR - 1) begin
        baud_cnt  <= 13'd0;
        baud_tick <= 1'b1;
      end else begin
        baud_cnt  <= baud_cnt + 1'b1;
        baud_tick <= 1'b0;
      end
    end
  end

  // Sampling tick generator (for RX)
  always @(posedge clk or posedge reset) begin
    if (reset) begin
      sample_cnt    <= 13'd0;
      sampling_tick <= 1'b0;
    end else begin
      if (sample_cnt == SAMPLE_DIVISOR - 1) begin
        sample_cnt    <= 13'd0;
        sampling_tick <= 1'b1;
      end else begin
        sample_cnt    <= sample_cnt + 1'b1;
        sampling_tick <= 1'b0;
      end
    end
  end

endmodule
