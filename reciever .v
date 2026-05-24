module receiver (
input clk ,reset ,RXD,
output reg [7:0] RXDATA,
output reg valid_rx ,parity_error ,stop_error 
);

parameter IDLE = 2'b00 ;
parameter DATA = 2'b01 ;
parameter PARITY_BIT = 2'b10 ;
parameter STOP_BIT = 2'b11 ;

reg [2:0] current_state ,next_state ;
reg [3:0] sample_cnt ;
reg [2:0] bit_index ;
reg [7:0] shift_reg ;
reg sampled_bit;
reg parity_calc;

always @(posedge clk or posedge reset) begin
	if (reset) begin 
 	  current_state  <= IDLE;
          sample_cnt     <= 4'd0;
          bit_index      <= 3'd0;
          shift_reg      <= 8'd0;
          parity_calc    <= 1'b0;
	end 
	else begin
	  current_state <= next_state;
	  
	  case (current_state)
	    IDLE: begin
            sample_cnt <= 4'd0;
            bit_index  <= 3'd0;
            end

           DATA: begin
           sample_cnt <= sample_cnt + 1;
            if (sample_cnt == 4'd7) begin
            sampled_bit <= RXD;
            shift_reg <= {shift_reg[6:0], RXD}; 
            bit_index <= bit_index + 1;
            parity_calc <= parity_calc ^ RXD;
            sample_cnt <= 0;
            end
          end

          PARITY_BIT: begin
          sample_cnt <= sample_cnt + 1;
          if (sample_cnt == 4'd7) begin
            sampled_bit <= RXD;
            sample_cnt  <= 0;
          end
        end

        STOP_BIT: begin
          sample_cnt <= sample_cnt + 1;
          if (sample_cnt == 4'd7) begin
            sampled_bit <= RXD;
            sample_cnt  <= 0;
          end
        end  
	  endcase 
	end 
end

 always @(*) begin
    next_state = current_state;

    case (current_state)
      IDLE: begin
        if (RXD == 1'b0)
          next_state = DATA;
      end

      DATA: begin
        if (bit_index == 3'd8)
          next_state = PARITY_BIT;
      end

      PARITY_BIT:
        next_state = STOP_BIT;

      STOP_BIT:
        next_state = IDLE;

      default:
        next_state = IDLE;
    endcase
  end

always @(posedge clk or posedge reset) begin
    if (reset) begin
      RXDATA       <= 8'd0;
      valid_rx     <= 1'b0;
      parity_error <= 1'b0;
      stop_error   <= 1'b0;
    end
    else begin
      valid_rx     <= 1'b0;
      parity_error <= 1'b0;
      stop_error   <= 1'b0;

      if (current_state == STOP_BIT && sample_cnt == 4'd7) begin
        RXDATA <= shift_reg;

        if (parity_calc != sampled_bit)
          parity_error <= 1'b1;

        if (sampled_bit != 1'b1)
          stop_error <= 1'b1;

        if ((parity_calc == sampled_bit) && (sampled_bit == 1'b1))
          valid_rx <= 1'b1;
      end
    end
  end

endmodule 
