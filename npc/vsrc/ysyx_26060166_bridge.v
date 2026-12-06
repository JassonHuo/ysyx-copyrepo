module ysyx_26060166_bridge(
  input clk,
  input rst,
  output io_master_awReady,
  input  io_master_awValid,
  input  [31:0] io_master_awaddr,
  input [3:0] io_master_awid,
  input [7:0] io_master_awlen,
  input [2:0] io_master_awsize,
  input [1:0] io_master_awburst,
  output io_master_wReady,
  input io_master_wValid,
  input  [31:0]io_master_wdata,
  input  [3:0] io_master_wstrb,
  input io_master_wlast,
  input io_master_bReady,
  output io_master_bValid,
  output  [1:0] io_master_bresp,
  output  [3:0] io_master_bid ,
  output io_master_arReady,
  input io_master_arValid,
  input [31:0] io_master_araddr,
  input [3:0] io_master_arid,
  input [7:0] io_master_arlen,
  input [2:0] io_master_arsize,
  input [1:0] io_master_arburst,
  input io_master_rReady,
  output io_master_rValid,
  output [1:0] io_master_rresp,
  output [31:0] io_master_rdata,
  output io_master_rlast,
  output [3:0] io_master_rid,

  input io_master_awReady_o,
  output  io_master_awValid_o,
  output  [31:0] io_master_awaddr_o,
  output [3:0] io_master_awid_o,
  output [7:0] io_master_awlen_o,
  output [2:0] io_master_awsize_o,
  output [1:0] io_master_awburst_o,
  input io_master_wReady_o,
  output io_master_wValid_o,
  output  [31:0]io_master_wdata_o,
  output  [3:0] io_master_wstrb_o,
  output io_master_wlast_o,
  output io_master_bReady_o,
  input io_master_bValid_o,
  input  [1:0] io_master_bresp_o,
  input  [3:0] io_master_bid_o,
  input io_master_arReady_o,
  output io_master_arValid_o,
  output [31:0] io_master_araddr_o,
  output [3:0] io_master_arid_o,
  output [7:0] io_master_arlen_o,
  output [2:0] io_master_arsize_o,
  output [1:0] io_master_arburst_o,
  output io_master_rReady_o,
  input io_master_rValid_o,
  input [1:0] io_master_rresp_o,
  input [31:0] io_master_rdata_o,
  input io_master_rlast_o,
  input [3:0] io_master_rid_o
);

`ifndef CONFIG_NPC
  assign io_master_awReady = io_master_awReady_o;
  assign io_master_wReady = io_master_wReady_o;
  assign io_master_bValid = io_master_bValid_o;
  assign io_master_bresp = io_master_bresp_o;
  assign io_master_bid = io_master_bid_o;
  assign io_master_arReady = io_master_arReady_o;
  assign io_master_rValid = io_master_rValid_o;
  assign io_master_rresp = io_master_rresp_o;
  assign io_master_rdata = io_master_rdata_o;
  assign io_master_rlast = io_master_rlast_o;
  assign io_master_rid = io_master_rid_o;

  assign io_master_awValid_o = io_master_awValid;
  assign io_master_awaddr_o = io_master_awaddr;
  assign io_master_awid_o = io_master_awid;
  assign io_master_awlen_o = io_master_awlen;
  assign io_master_awsize_o = io_master_awsize;
  assign io_master_awburst_o = io_master_awburst;
  assign io_master_wValid_o = io_master_wValid;
  assign io_master_wdata_o = io_master_wdata;
  assign io_master_wstrb_o = io_master_wstrb;
  assign io_master_wlast_o = io_master_wlast;
  assign io_master_bReady_o = io_master_bReady;
  assign io_master_arValid_o = io_master_arValid;
  assign io_master_araddr_o = io_master_araddr;
  assign io_master_arid_o = io_master_arid;
  assign io_master_arlen_o = io_master_arlen;
  assign io_master_arsize_o = io_master_arsize;
  assign io_master_arburst_o = io_master_arburst;
  assign io_master_rReady_o = io_master_rReady;
`else
  /*
  assign io_master_awReady = 1;
  assign io_master_wReady = 1;
  assign io_master_bValid = 1;
  assign io_master_bresp = 1;
  assign io_master_bid = 1;
  assign io_master_arReady = 1;
  assign io_master_rValid = 1;
  assign io_master_rresp = 1;
  assign io_master_rdata = 1;
  assign io_master_rlast = 1;
  assign io_master_rid = 1;
  */

  reg [31: 0] addr;
  reg [31: 0] data;
  reg [1: 0] burst_type;
  reg [7: 0] burst_len;
  reg [7: 0] beats;

  localparam IDLE = 0, READ = 2, OUT_RDATA = 3, WRITE = 4;
  localparam WAIT_BREADY = 5;
  reg [2: 0] state, next_state;
  always@(*)begin
	if(rst)
	  next_state = IDLE;
	else begin
	  case(state)
		IDLE: next_state = io_master_arValid ? READ:
		  (io_master_awValid ? WRITE: IDLE);
		READ: next_state = OUT_RDATA;
		WRITE: next_state = WAIT_BREADY;
		OUT_RDATA: next_state = io_master_rReady ? IDLE: OUT_RDATA;
		WAIT_BREADY: next_state = io_master_bReady ? IDLE: WAIT_BREADY;
		default: next_state = IDLE;
	  endcase
	end
  end

  always@(posedge clk)begin
	if(rst)
	  state <= IDLE;
	else
	  state <= next_state;
  end

  always@(posedge clk)begin
	if(rst)begin
	  burst_type <= 2'b0;
	  burst_len <= 8'b0;
	end
	else begin
	  if(state == IDLE & io_master_arValid)begin
		burst_type <= io_master_arburst;
		burst_len <= io_master_arlen;
	  end
	end
  end

  always@(posedge clk)begin
	if(rst)
	  beats <= 0;
	else if(io_master_arValid & io_master_arReady)
	  beats <= burst_len + 1;
	else if(io_master_rValid & io_master_rReady)
	  beats <= beats - 1;
  end

  always@(posedge clk)begin
	if(rst)
	  addr <= 32'b0;
	else if(state == IDLE)
		addr <= io_master_arValid ? io_master_araddr:
			(io_master_awValid ? io_master_awaddr: 32'h0);
	else if(burst_type != 0 & beats != 0)
	  addr <= addr + 4;
  end

  always@(posedge clk)begin
	if(rst)
	  data <= 32'b0;
	else begin
	  if(state == READ)
		data <= pmem_read(addr);
	  else if(state == IDLE && io_master_wValid)
		data <= io_master_wdata;
	end
  end

  always@(posedge clk)begin
	if(!rst)begin
	  if(state == WRITE)
		pmem_write(addr, data, {4'b0, io_master_wstrb});
	end
  end

  assign io_master_arReady = (state == IDLE);
  assign io_master_awReady = (state == IDLE);
  assign io_master_wReady = (state == IDLE);
  assign io_master_rdata = data;
  assign io_master_rValid = (state == OUT_RDATA);
  assign io_master_bValid = (state == WAIT_BREADY);
  assign io_master_bresp = 0;
  assign io_master_rlast = (beats == 1) & (io_master_rValid & io_master_rReady);

  assign io_master_awValid_o = 0;
  assign io_master_awaddr_o = 0;
  assign io_master_awid_o = 0;
  assign io_master_awlen_o = 0;
  assign io_master_awsize_o = 0;
  assign io_master_awburst_o = 0;
  assign io_master_wValid_o = 0;
  assign io_master_wdata_o = 0;
  assign io_master_wstrb_o = 0;
  assign io_master_wlast_o = 0;
  assign io_master_bReady_o = 0;
  assign io_master_arValid_o = 0;
  assign io_master_araddr_o = 0;
  assign io_master_arid_o = 0;
  assign io_master_arlen_o = 0;
  assign io_master_arsize_o = 0;
  assign io_master_arburst_o = 0;
  assign io_master_rReady_o = 0;
`endif

endmodule
