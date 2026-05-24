module transmitter (
input clk ,reset ,transmit ,
input [7:0] TXDATA ,
output reg TXD ,busy 
);

parameter IDLE = 3'b000;
parameter START_BIT = 3'b001;
parameter DATA_BIT  = 3'b010;
parameter PARITY_BIT = 3'b011;
parameter STOP_BIT = 3'b100;

reg [2:0] current_state ,next_state;
reg [2:0] bit_index ;
reg [7:0] shift_reg ;
reg parity ;


always @(posedge clk or posedge reset) begin
	if (reset)
	current_state <= IDLE ;
	else 
	current_state <= next_state ;
end


always @(*) begin 
	case (current_state) 
	IDLE : begin 
	  if (transmit)
	  next_state = START_BIT ;
	  else 
	  next_state = IDLE ;
		end
	  
	START_BIT :
	  next_state = DATA_BIT ;

	DATA_BIT :begin
	  if (bit_index == 3'd7)
  	  next_state = PARITY_BIT ;
	  else 
	  next_state = DATA_BIT ;
	  end 

	PARITY_BIT :
	  next_state = STOP_BIT ;

	STOP_BIT :
	  next_state = IDLE ;

	default :
	  next_state = IDLE ;
	endcase

end 

always @(posedge clk or posedge reset) begin 
	if (reset) begin 
	  TXD <= 1'b1;
	  busy <= 1'b0;
	  shift_reg <= 8'd0;
	  bit_index <= 3'd0;
	  parity <= 1'b0;
	  end

	else begin 
	  case (current_state)
	   IDLE : begin 
	      TXD <= 1'b1;       
              busy <= 1'b0;
              bit_index <= 3'd0;
	  if (transmit) begin
              shift_reg <= TXDATA;
              parity <= ^TXDATA;  
              busy <= 1'b1;
              end
	end 

	  START_BIT :begin
              TXD <= 1'b0;  
              end

	  DATA_BIT : begin
              TXD <= shift_reg[0];            
              shift_reg <= shift_reg >> 1;    
              bit_index <= bit_index + 1;
	      end

	  PARITY_BIT: begin
              TXD <= parity;
              end

          STOP_BIT: begin
              TXD <= 1'b1;   
              busy <= 1'b0;
              end

	  default: begin
              TXD <= 1'b1;
              busy <= 1'b0;
              end

	   endcase 
   end 
	 
end

endmodule 
