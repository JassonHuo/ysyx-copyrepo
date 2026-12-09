module apb_delayer(
  input         clock,
  input         reset,
  input  [31:0] in_paddr,
  input         in_psel,
  input         in_penable,
  input  [2:0]  in_pprot,
  input         in_pwrite,
  input  [31:0] in_pwdata,
  input  [3:0]  in_pstrb,
  output        in_pready,
  output [31:0] in_prdata,
  output        in_pslverr,

  output [31:0] out_paddr,
  output        out_psel,
  output        out_penable,
  output [2:0]  out_pprot,
  output        out_pwrite,
  output [31:0] out_pwdata,
  output [3:0]  out_pstrb,
  input         out_pready,
  input  [31:0] out_prdata,
  input         out_pslverr
);

//  r = 8.97657, s = 128
  integer rs = 1149;
  reg [31: 0] delay;
  reg [31: 0] data;
  reg pslverr;

  localparam IDLE = 0, WAIT_DATA = 1, DELAY = 2, OUT = 3;
  reg [1: 0] state, next_state;

  always@(*)begin
	if(reset)
	  next_state = IDLE;
	else begin
	  case(state)
		IDLE: next_state = in_psel ? WAIT_DATA: IDLE;
		WAIT_DATA: next_state = out_pready ? DELAY: WAIT_DATA;
		DELAY: next_state = (delay == 0) ? OUT: DELAY;
		OUT: next_state = IDLE;
		default: next_state = IDLE;
	  endcase
	end
  end

  always@(posedge clock)begin
	if(reset)
	  state <= IDLE;
	else
	  state <= next_state;
  end

  always@(posedge clock) begin
	if(reset)begin
	  delay <= 0;
	  data <= 0;
	  pslverr <= 0;
	end
	else begin
	  if(state == WAIT_DATA)begin
		if(next_state == WAIT_DATA)
		  delay <= delay + rs;
		else 
		  delay <= delay >> 7;
	  end
	  else if(state == DELAY)
		delay <= delay - 1;
	  else if(state == IDLE)
		delay <= 0;
	  if(out_pready)begin
		data <= out_prdata;
		pslverr <= out_pslverr;
	  end
	end
  end

  assign in_prdata = data;
  assign in_pready = (state == OUT);
  assign in_pslverr = (state == OUT) & pslverr;

  assign out_paddr   = in_paddr;
  assign out_psel    = in_psel & (state == IDLE || state == WAIT_DATA);
  assign out_penable = in_penable & (state == IDLE || state == WAIT_DATA);
  assign out_pprot   = in_pprot;
  assign out_pwrite  = in_pwrite & (state == IDLE || state == WAIT_DATA);
  assign out_pwdata  = in_pwdata;
  assign out_pstrb   = in_pstrb;
  /*
  assign in_pready   = out_pready;
  assign in_prdata   = out_prdata;
  assign in_pslverr  = out_pslverr;
  */

endmodule
