module bitrev (
  input  sck,
  input  ss,
  input  mosi,
  output reg miso
);
//  assign miso = 1'b1;
  
  reg [3: 0] counter;
  reg [7: 0] data;

  reg state, next_state;
  parameter IN = 0, OUT = 1;
  always@(*)begin
	if(ss)
	  next_state = IN;
	else begin
	  case(state)
		IN: next_state = (counter == 7) ? OUT: IN;
		OUT: next_state = (counter == 7) ? IN: OUT;
		default: next_state = IN;
	  endcase
	end
  end
  always@(posedge sck)begin
	if(ss)
	  state <= IN;
	else begin
	  state <= next_state;
	  counter <= (counter == 7 ? 0: counter + 1);
	end
  end

  always@(posedge sck)begin
	if(~ss & ~state)begin
	  data <= {data[6: 0], mosi};
	end
	else if(~ss & state)begin
	  data <= {1'b0, data[7: 1]};
	end
	else
	  data <= 8'b0;
  end
  
  always@(negedge sck)begin
	if(ss)
	  miso <= 1'b1;
	else
	  miso <= state | next_state ? data[0]: 1'b0;
  end
//  assign miso = (state ? data[0]: 1'b0);
//  assign miso = (ss ? 1'b1: (state ? data[0]: 1'b0));

endmodule
