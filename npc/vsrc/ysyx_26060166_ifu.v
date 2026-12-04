`include "global.vh"
`ifdef VERILATOR
  import "DPI-C" function void ifu_plusOne();
  import "DPI-C" function void if_layplusOne();
  import "DPI-C" function void if_buswait_plusOne();
  import "DPI-C" function void if_validwait_plusOne();
  import "DPI-C" function void if_donewait_plusOne();
`endif
module ysyx_26060166_ifu(
  input clk,
  input rst,
  input [31: 0] pc_in,
  input pc_en,

//  output [31: 0] inst_addr,

  output [31: 0] inst_out,
  output [31: 0] pc_sync_out,
  output valid,
  input ready,

  output [31: 0] pc_out,
  input done,

  input arReady,
  output arValid,
  output [31:0] araddr,
  output [3:0] arid,//
  output [7:0] arlen,//
  output [2:0] arsize,//
  output [1:0] arburst,//
  output rReady,
  input rValid,
  input [1:0] rresp,
  input [31:0] rdata,
  input rlast,//
  input [3:0] rid//
);

  assign arid = 4'b0;

  parameter NOP = 32'h00000013;

  assign arlen = 8'b0;
  assign arsize = `SIZE4;
  assign arburst = `BURST_FIXED;

  reg [2: 0] state, next_state;
  parameter IF_WAITARREADY = 0, IF_WAITRVALID = 1, IF_RREADY = 2, IF_RUN = 3, WAIT_DONE = 4;
  always@(*)begin
	if(rst)
	  next_state = IF_WAITARREADY;
	else begin
	  case(state)
		IF_WAITARREADY: next_state = arReady ? IF_WAITRVALID: IF_WAITARREADY;
		IF_WAITRVALID: next_state = rValid ? IF_RREADY: IF_WAITRVALID;
		IF_RREADY: next_state = IF_RUN;
		IF_RUN: next_state = ready ? WAIT_DONE: IF_RUN;
		WAIT_DONE: next_state = done ? IF_WAITARREADY: WAIT_DONE;
		default: next_state = IF_WAITARREADY;
	  endcase
	end
  end

  always@(posedge clk)begin
	if(rst)
	  state <= IF_WAITARREADY;
	else
	  state <= next_state;
  end

  assign valid = (state == IF_RUN);
  
  reg [31: 0] inst;
  assign arValid = rst ? 1'b0: (state == IF_WAITARREADY);
  assign rReady = (state == IF_RREADY);
  assign araddr = pc_out;

  always@(posedge clk)begin
	if(rValid & rReady)
	  inst <= rdata;
  end
  assign inst_out = inst;

  ysyx_26060166_pc pc0(
	.pc_en(done & pc_en),
	.pc_in(pc_in),
	.rst(rst),
	.clk(clk),
	.pc_out(pc_out),
	.pc_sync(pc_sync_out)
  );

`ifdef VERILATOR
  always@(posedge clk)begin
	if(rValid && rReady)
	  ifu_plusOne();
	if((state == IF_WAITARREADY && arReady) || state == IF_WAITRVALID || state == IF_RREADY)
	  if_layplusOne();
	if(rValid && !rReady)
	  if_buswait_plusOne();
	if(state == IF_RUN && !ready)
	  if_validwait_plusOne();
	if(state == WAIT_DONE && !done)
	  if_donewait_plusOne();
  end

  wire [6: 0] opcode = inst_out[6: 0];
  wire [2: 0] funct3 = inst_out[14: 12];
  always@(posedge clk)begin
	if(valid)begin
	  case(opcode)
		7'b0110111, 7'b0010111, 7'b0010011, 7'b0110011: compute_plusOne();
		7'b0000011, 7'b0100011: lsinst_plusOne();
		7'b1101111, 7'b1100111: jmp_plusOne();
		7'b1100011: branch_plusOne();
		7'b1110011: begin
		  case(funct3)
			3'b000: sys_plusOne();
			3'b001, 3'b010, 3'b011, 3'b101, 3'b110, 3'b111: csr_plusOne();
			default:;
		  endcase
		end
		default:;
	  endcase
	end
  end
`endif

endmodule
