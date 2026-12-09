module ps2_top_apb(
  input         clock,
  input         reset,
  input  [31:0] in_paddr,
  input         in_psel,
  input         in_penable,
  input  [2:0]  in_pprot,
  input         in_pwrite,
  input  [31:0] in_pwdata,
  input  [3:0]  in_pstrb,
  output  reg   in_pready,
  output reg [31:0] in_prdata,
  output        in_pslverr,

  input         ps2_clk,
  input         ps2_data
);

  localparam NONE = 0, ACCESS = 1;
  reg state, next_state;
  wire [7: 0] kbd_data;
  wire kbd_empty;

  always@(*)begin
	if(!in_psel)
	  next_state = NONE;
	else begin
	  case(state)
		NONE: next_state = (in_psel ? ACCESS: NONE);
		ACCESS: next_state = (in_psel ? ACCESS: NONE);
		default: next_state = NONE;
	  endcase
	end
  end

  always@(posedge clock)begin
	if(!in_psel)
	  state <= NONE;
	else
	  state <= next_state;
  end

  always@(*)begin
	in_pready = 0;
	in_prdata = 32'b0;
	if(state == ACCESS)begin
	  in_pready = 1;
	  in_prdata = (kbd_empty ? 32'b0: {24'b0, kbd_data});
	end
  end

//  assign in_pslverr = (in_psel && (in_penable || in_paddr != 32'h10011000));

  ps2_queue kbd(
	.clk(ps2_clk),
	.rclk(clock),
	.data(ps2_data),
	.reset(reset),
	.get(in_psel && in_penable && !in_pwrite && in_pready),
	.empty(kbd_empty),
	.data_out(kbd_data)
  );

endmodule

module ps2_queue(
  input clk,
  input rclk,
  input data,
  input reset,
  input get,
  output empty,
  output [7: 0] data_out
);

  reg [7: 0] fifo[0: 127];
  reg [7: 0] tmp;
  reg [6: 0] head;
  reg [6: 0] tail;
  reg [2: 0] counter;
  localparam NONE = 0, DATA_IN = 1, P_IN = 2, DONE = 3;
  reg [1: 0] state;
  always@(negedge clk)begin
	if(reset)begin
	  state <= NONE;
	  counter <= 3'b0;
	end
	else begin
	  case(state)
		NONE: state <= (~data ? DATA_IN: NONE);
		DATA_IN:begin
		  counter <= counter + 1;
		  state <= (&counter ? P_IN: DATA_IN);
		  tmp <= {data, tmp[7: 1]};
		end
		P_IN: state <= DONE;
		DONE:begin
		  state <= (data ? NONE: DONE);
		  tmp <= 0;
		end
	  endcase
	end
  end

  always@(negedge clk)begin
	integer i;
	if(reset) begin
	  for(i = 0; i < 128; i = i + 1)
		fifo[i] <= 8'b0;
	  tail <= 7'b0;
	end
	else begin
	  if(state == DONE && data == 1)begin
		fifo[tail] <= tmp;
		tail <= tail + 1;
	  end
	end
  end

  always@(posedge rclk)begin
	if(reset) head <= 7'b0;
	else if((get && !empty) || head == tail + 1) head <= head + 1;
  end

  assign data_out = fifo[head];
  assign empty = (head == tail);

endmodule
