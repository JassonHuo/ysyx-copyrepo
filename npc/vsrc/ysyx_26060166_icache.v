`include "global.vh"
`ifdef VERILATOR
  import "DPI-C" function void icache_miss_plusOne();
  import "DPI-C" function void icache_miss_layout_plusOne();
  import "DPI-C" function void icache_acc_layout_plusOne();
`endif
module ysyx_26060166_icache(
  input clk,
  input rst,
  output arReady_i,
  input arValid_i,
  input [31:0] araddr_i,
  input [3:0] arid_i,
  input [7:0] arlen_i,
  input [2:0] arsize_i,
  input [1:0] arburst_i,
  input rReady_i,
  output rValid_i,
  output [1:0] rresp_i,
  output [31:0] rdata_i,
  output rlast_i,
  output [3:0] rid_i,

  input arReady_o,
  output arValid_o,
  output [31:0] araddr_o,
  output [3:0] arid_o,
  output [7:0] arlen_o,
  output [2:0] arsize_o,
  output [1:0] arburst_o,
  output rReady_o,
  input rValid_o,
  input [1:0] rresp_o,
  input [31:0] rdata_o,
  input rlast_o,
  input [3:0] rid_o
);

  localparam M = 2, N = 4;
  localparam METADATA = 31 - M - N + 1 + 1;
  localparam CS = METADATA + (1 << M) * 8;
  reg [31: 0] addr;
  reg [CS - 1: 0] cache[0: (1 << N) - 1];

  wire [31 - M - N: 0] tag = addr[31: M + N];
  wire [N - 1: 0] index = addr[M + N - 1: M];
  wire [M - 1: 0] offset = addr[M - 1: 0];

  wire cache_valid = cache[index][CS - 1];
  wire [31 - M - N: 0] cache_tag = cache[index][CS - 2 -: METADATA - 1];
  wire miss = ~(cache_valid & (cache_tag == tag));

  localparam IDLE = 0, READ = 1, WAIT_ARREADY = 3, WAIT_RVALID = 4;
  localparam WAIT_RREADY = 8;
  reg [3: 0] state, next_state;
  always@(*)begin
	if(rst)
	  next_state = IDLE;
	else begin
	  case(state)
		IDLE: next_state = arValid_i ? READ: IDLE;
		READ: next_state = (miss | (addr[31 -: 8] == 8'h0F)) ? WAIT_ARREADY: WAIT_RREADY;
		WAIT_ARREADY: next_state = arReady_o ? WAIT_RVALID: WAIT_ARREADY;
		WAIT_RVALID: next_state = (rValid_o & rlast_o) ? WAIT_RREADY: WAIT_RVALID;
		WAIT_RREADY: next_state = rReady_i ? IDLE: WAIT_RREADY;
		default: next_state = IDLE;
	  endcase
	end
  end

  assign arReady_i = (state == IDLE);
  assign rValid_i = (state == WAIT_RREADY);
  assign rdata_i = (state == WAIT_RREADY) ? cache[index][offset * 8 +: 32]: 0;
  assign rlast_i = (state == WAIT_RREADY);
  assign rid_i = 0;

  localparam BURST_LEN = 1 << (M - 2);
  assign arValid_o = (state == WAIT_ARREADY);
  assign araddr_o = (state == WAIT_ARREADY) ? addr & {{(32 - M){1'b1}}, {M{1'b0}}}: 0;
  assign arlen_o = BURST_LEN - 1;
  assign arsize_o = `SIZE4;
  assign arburst_o = 1;
  assign rReady_o = (state == WAIT_RVALID);

  reg [BURST_LEN - 1: 0] beat;

  always@(posedge clk)begin
	if(rst | state == IDLE)
	  beat <= 0;
	else if(rValid_o & rReady_o)
	  beat <= beat + 1;
  end

  always@(posedge clk)begin
	if(rst)
	  state <= 0;
	else 
	  state <= next_state;
  end

  always@(posedge clk)begin
	if(rst)
	  addr <= 32'b0;
	else if(state == IDLE && arValid_i)
	  addr <= araddr_i;
  end

  always@(posedge clk)begin
	integer i;
	if(rst)
	  for(i = 0; i < (1 << N); i = i + 1)
		cache[i] <= 0;
	else begin
	  if(state == WAIT_RVALID & rValid_o)begin
		cache[index][CS - 1] = 1'b1;
		cache[index][CS - 2 -: METADATA - 1] = addr[31: M + N];
		cache[index][beat * 8 +: (1 << M) * 8] = rdata_o;
	  end
	end
  end

  `ifdef VERILATOR
	always @(posedge clk) begin
	  if(rValid_o & rReady_o & rlast_o)
		icache_miss_plusOne();
	  if(state == WAIT_ARREADY | state == WAIT_RVALID)
		icache_miss_layout_plusOne();
	  else if(state != IDLE || (arValid_i & arReady_i))
		icache_acc_layout_plusOne();
	end
  `endif

endmodule
