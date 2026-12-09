module gpio_top_apb(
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
  output reg    in_pslverr,

  output [15:0] gpio_out,
  input  [15:0] gpio_in,
  output [7:0]  gpio_seg_0,
  output [7:0]  gpio_seg_1,
  output [7:0]  gpio_seg_2,
  output [7:0]  gpio_seg_3,
  output [7:0]  gpio_seg_4,
  output [7:0]  gpio_seg_5,
  output [7:0]  gpio_seg_6,
  output [7:0]  gpio_seg_7
);

  reg [31: 0] addr;
  reg [31: 0] wdata;
  reg [31: 0] seg_reg;
  reg [31: 0] led_reg;

  assign gpio_out = led_reg[15: 0];

  localparam NONE = 0, ACCESS = 1;
  reg state, next_state;
  always@(*)begin
	if(reset)
	  next_state = NONE;
	else begin
	  case(state)
		NONE: next_state = in_psel ? ACCESS: NONE;
		ACCESS: next_state = in_psel ? ACCESS: NONE;
	  endcase
	end
  end

  always@(posedge clock)begin
	if(reset)
	  state <= NONE;
	else
	  state <= next_state;
  end

  always@(posedge clock)begin
	if(reset)
	  addr <= 32'b0;
	if(in_psel)begin
	  addr <= in_paddr;
	  if(in_pwrite)
		wdata <= in_pwdata;
	end
  end

  always@(posedge clock)begin
	integer i;
	if(state == ACCESS && in_pwrite && in_pready)begin
	  case(addr)
		32'h10002000: begin
		  for(i = 0; i < 4; i = i + 1)
			if(in_pstrb[i]) led_reg[i * 8 +: 8] <= in_pwdata[i * 8 +: 8];
		end
		32'h10002008: begin
		  for(i = 0; i < 4; i = i + 1)
			if(in_pstrb[i]) seg_reg[i * 8 +: 8] <= in_pwdata[i * 8 +: 8];
		end
		default: in_pslverr <= 1;
	  endcase
	end
  end

  always@(*)begin
	if(state == ACCESS && !in_pwrite)begin
	  case(addr)
		32'h10002000: in_prdata = led_reg;
		32'h10002004: in_prdata = {16'b0, gpio_in};
		32'h10002008: in_prdata = seg_reg;
		default: in_prdata = 32'h0;
	  endcase
	end
  end

  assign in_pready = (state == ACCESS);

	seg_mod seg0(
	  .data_in(seg_reg[0 * 4 +: 4]),
	  .seg_out(gpio_seg_0)
	);
	seg_mod seg1(
	  .data_in(seg_reg[1 * 4 +: 4]),
	  .seg_out(gpio_seg_1)
	);
	seg_mod seg2(
	  .data_in(seg_reg[2 * 4 +: 4]),
	  .seg_out(gpio_seg_2)
	);
	seg_mod seg3(
	  .data_in(seg_reg[3 * 4 +: 4]),
	  .seg_out(gpio_seg_3)
	);
	seg_mod seg4(
	  .data_in(seg_reg[4 * 4 +: 4]),
	  .seg_out(gpio_seg_4)
	);
	seg_mod seg5(
	  .data_in(seg_reg[5 * 4 +: 4]),
	  .seg_out(gpio_seg_5)
	);
	seg_mod seg6(
	  .data_in(seg_reg[6 * 4 +: 4]),
	  .seg_out(gpio_seg_6)
	);
	seg_mod seg7(
	  .data_in(seg_reg[7 * 4 +: 4]),
	  .seg_out(gpio_seg_7)
	);

endmodule

module seg_mod(
  input [3: 0] data_in,
  output reg [7: 0] seg_out
);

  always@(*)begin
	case(data_in)
	  	0 : seg_out = 8'b00000011;
		1 : seg_out = 8'b10011111;
	    2 : seg_out = 8'b00100101;
	    3 : seg_out = 8'b00001101;
	    4 : seg_out = 8'b10011001;
	    5 : seg_out = 8'b01001001;
	    6 : seg_out = 8'b01000001;
	    7 : seg_out = 8'b00011111;
	    8 : seg_out = 8'b00000001;
	    9 : seg_out = 8'b00001001;
        10: seg_out = 8'b00010001;
        11: seg_out = 8'b11000001;
        12: seg_out = 8'b01100011;
        13: seg_out = 8'b10000101;
        14: seg_out = 8'b01100001;
        15: seg_out = 8'b01110001;
		default: seg_out = 8'b000000111;
	endcase
  end

endmodule
