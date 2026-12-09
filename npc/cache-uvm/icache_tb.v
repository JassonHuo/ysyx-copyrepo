module Memory(
  input clk,
  input [31: 0] araddr,
  input arValid,
  output arReady,
  input rReady,
  output rValid,
  output rlast,
  output [31: 0] rdata,
  input [31: 0] ref_addr,
  output [31: 0] ref_data
);

  localparam mem_size = 1024;
  reg [31: 0] Mem[0: 255];
  localparam IDLE = 0, ARREADY = 1, WAIT_RREADY = 2;
  reg [1: 0] state, next_state;
  reg [31: 0] addr;

	integer i;
	initial for(i = 0; i < mem_size / 4; i = i + 1) Mem[i] <= i;

  always@(*) begin
	case(state)
	  IDLE: next_state = arValid ? ARREADY: IDLE;
	  ARREADY: next_state = WAIT_RREADY;
	  WAIT_RREADY: next_state = rReady ? IDLE: WAIT_RREADY;
	  default: next_state = IDLE;
	endcase
  end

  always@(posedge clk)begin
	state <= next_state;
  end

  always @(posedge clk) begin
	if(state == IDLE & arValid)
	  addr <= araddr;
  end

  assign arReady = (state == ARREADY);
  assign rValid = (state == WAIT_RREADY);
  assign rdata = Mem[addr >> 2];
  assign ref_data = Mem[ref_addr >> 2];
  assign rlast = (state == WAIT_RREADY);

endmodule

module icache_tb(
  input clk,
  input [31: 0] addr_in
);

  wire [31: 0] addr;
  wire [31: 0] ref_data;
  reg [31: 0] dut_data;
  wire [31: 0] ref_check;

  reg [3: 0] rst_cnt;
  initial rst_cnt = 0;
  wire rst = (rst_cnt != 4'd10);
  always@(posedge clk) if(rst) rst_cnt <= rst_cnt + 1;

  wire arReady_tb_cache;
  wire arValid_tb_cache;
  wire [31:0] araddr_tb_cache;
  wire [3:0] arid_tb_cache;
  wire [7:0] arlen_tb_cache;
  wire [2:0] arsize_tb_cache;
  wire [1:0] arburst_tb_cache;
  wire rReady_tb_cache;
  wire rValid_tb_cache;
  wire [1:0] rresp_tb_cache;
  wire [31:0] rdata_tb_cache;
  wire rlast_tb_cache;
  wire [3:0] rid_tb_cache;

  wire arReady_cache_mem;
  wire arValid_cache_mem;
  wire [31:0] araddr_cache_mem;
  wire [3:0] arid_cache_mem;
  wire [7:0] arlen_cache_mem;
  wire [2:0] arsize_cache_mem;
  wire [1:0] arburst_cache_mem;
  wire rReady_cache_mem;
  wire rValid_cache_mem;
  wire [1:0] rresp_cache_mem;
  wire [31:0] rdata_cache_mem;
  wire rlast_cache_mem;
  wire [3:0] rid_cache_mem;

  assign araddr_tb_cache = addr;

  assign addr = addr_in;
  reg [31: 0] ref_addr;
  always @(posedge clk) begin
	if(!rst && state == WAIT_ARREADY && arReady_tb_cache)
	  ref_addr <= addr_in;
  end

  localparam WAIT_ARREADY = 0, WAIT_RVALID = 1, ASSERT = 2;
  reg [1: 0] state, next_state;

  always @(*) begin
	if(rst)
	  next_state = WAIT_ARREADY;
	else begin
	  case(state)
		WAIT_ARREADY: next_state = arReady_tb_cache ? WAIT_RVALID: WAIT_ARREADY;
		WAIT_RVALID: next_state = rValid_tb_cache ? ASSERT: WAIT_RVALID;
		ASSERT: next_state = WAIT_ARREADY;
		default: next_state = WAIT_ARREADY;
	  endcase
	end
  end

  always@(posedge clk)begin
	if(rst)
	  state <= WAIT_ARREADY;
	else 
	  state <= next_state;
  end

  always@(posedge clk)begin
	if(rValid_tb_cache & rReady_tb_cache)
	  dut_data <= rdata_tb_cache;
	else dut_data <= 0;
  end

  assign arValid_tb_cache = (state == WAIT_ARREADY);
  assign rReady_tb_cache = (state == WAIT_RVALID);
  assign ref_check = (state == ASSERT ? ref_data: 32'b0);

  `ifdef FORMAL
	always @(*) begin
	  Assert: assert(rst || state != ASSERT || ref_check == dut_data);
	  assume(addr_in[1: 0] == 2'b00);
	  assume(addr_in < 32'd1024);
	end
  `endif

  Memory mem(
    .clk(clk),
    .araddr(araddr_cache_mem),
    .arValid(arValid_cache_mem),
    .arReady(arReady_cache_mem),
    .rReady(rReady_cache_mem),
    .rValid(rValid_cache_mem),
    .rdata(rdata_cache_mem),
    .ref_addr(ref_addr),
    .ref_data(ref_data),
	.rlast(rlast_cache_mem)
  );

  ysyx_26060166_icache icache(
    .clk(clk),
    .rst(rst),
    .arReady_i(arReady_tb_cache),
    .arValid_i(arValid_tb_cache),
    .araddr_i(araddr_tb_cache),
    .arid_i(arid_tb_cache),
    .arlen_i(arlen_tb_cache),
    .arsize_i(arsize_tb_cache),
    .arburst_i(arburst_tb_cache),
    .rReady_i(rReady_tb_cache),
    .rValid_i(rValid_tb_cache),
    .rresp_i(rresp_tb_cache),
    .rdata_i(rdata_tb_cache),
    .rlast_i(rlast_tb_cache),
    .rid_i(rid_tb_cache),

    .arReady_o(arReady_cache_mem),
    .arValid_o(arValid_cache_mem),
    .araddr_o(araddr_cache_mem),
    .arid_o(arid_cache_mem),
    .arlen_o(arlen_cache_mem),
    .arsize_o(arsize_cache_mem),
    .arburst_o(arburst_cache_mem),
    .rReady_o(rReady_cache_mem),
    .rValid_o(rValid_cache_mem),
    .rresp_o(rresp_cache_mem),
    .rdata_o(rdata_cache_mem),
    .rlast_o(rlast_cache_mem),
    .rid_o(rid_cache_mem)
  );

endmodule
