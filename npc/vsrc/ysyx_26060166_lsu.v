`ifdef VERILATOR
import "DPI-C" function int pmem_read(input int raddr);
import "DPI-C" function void pmem_write(input int waddr, input int wdata, input byte wmask);
import "DPI-C" function void lsu_plusOne();
import "DPI-C" function void ls_layplusOne();
`endif

module ysyx_26060166_lsu(
  input clk,
  input rst,
  input [31: 0] pc_sync_in,
  input [31: 0] pc_in,

  input [31: 0] alu,
  input [2: 0] pc_src,
  input [2: 0] reg_src,
  input [3: 0] rd_addr,
  input wen,

  input [31: 0] imm,

  input [31: 0] pc_plus_imm,

  input mem_wen,
  input mem_valid,
  input [31: 0] src2,

  input [1: 0] width,
  input is_signed,

  
  input [2: 0] csr_type,
  input [31: 0] csr_imm,
  input [31: 0] csr_data_in,
  input [11: 0] csr_addr,
  input [31: 0] src1,
  input ebreak,

  output [2: 0] csr_type_out,
  output [31: 0] csr_imm_out,
  output [31: 0] csr_data_out,
  output [11: 0] csr_addr_out,
  output [31: 0] src1_out,

  output [31: 0] pc_sync_out,
  output [31: 0] pc_out,
  output [31: 0] alu_out,
  output [2: 0] pc_src_out,
  output [2: 0] reg_src_out,
  output [3: 0] rd_addr_out,
  output wen_out,

  output [31: 0] imm_out,

  output [31: 0] pc_plus_imm_out,
  output reg [31: 0] rdata,
  output ebreak_out,

  input valid_pre,
  output ready_pre,
  output valid_aft,
  input ready_aft,

  input  awReady,
  output awValid,
  output [31:0] awaddr,
  output [3:0] awid,
  output [7:0] awlen,
  output [2:0] awsize,
  output [1:0] awburst,
  input wReady,
  output wValid,
  output [31:0]wdata,
  output [3:0] wstrb,
  output wlast,
  output bReady,
  input bValid,
  input  [1:0] bresp,
  input  [3:0] bid ,
  input arReady,
  output arValid,
  output [31:0] araddr,
  output [3:0] arid,
  output [7:0] arlen,
  output [2:0] arsize,
  output [1:0] arburst,
  output rReady,
  input rValid,
  input [1:0] rresp,
  input [31:0] lsu_rdata,
  input rlast,
  input [3:0] rid
);

/*
  //lsfm
  reg [7: 0] lsfm;
  reg [7: 0] counter;
  initial begin
	lsfm = 8'b00101001;
  end
  
  always@(posedge clk)begin
	lsfm <= {lsfm[6: 0], lsfm[0] ^ lsfm[3] ^ lsfm[7] ^ lsfm[2]};
  end
  //end
*/
  assign awid = 4'b0;
  wire pre_succ;
  wire [3: 0] mask;

  parameter IDLE = 0, WAIT_ARREADY = 1, WAIT_RVALID = 2, RREADY = 3;
  parameter WAIT_READY = 4, WAIT_BVALID = 5, BREADY = 6;
  parameter RUN = 7;
  reg [2: 0] state, next_state;
  always@(*)begin
	if(rst)
	  next_state = IDLE;
	else begin
	  case(state)
		IDLE: next_state = pre_succ ? (mem_valid ? (mem_wen ? WAIT_READY: WAIT_ARREADY): RUN): IDLE;
		WAIT_ARREADY: next_state = arReady ? WAIT_RVALID: WAIT_ARREADY;
		WAIT_RVALID: next_state = rValid ? RREADY: WAIT_RVALID;
		RREADY: next_state = RUN;
		WAIT_READY: next_state = (awReady & wReady) ? WAIT_BVALID: WAIT_READY;
		WAIT_BVALID: next_state = bValid ? BREADY: WAIT_BVALID;
		BREADY: next_state = RUN;
		RUN: next_state = ready_aft ? IDLE: RUN;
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

  reg [31: 0] pc_sync_reg;
  reg [31: 0] pc_reg;

  reg [31: 0] alu_reg;
  reg [2: 0] pc_src_reg;
  reg [2: 0] reg_src_reg;
  reg [3: 0] rd_addr_reg;
  reg wen_reg;

  reg [31: 0] imm_reg;

  reg [31: 0] pc_plus_imm_reg;

  reg mem_wen_reg;
  reg mem_valid_reg;
  reg [31: 0] src2_reg;

  reg [1: 0] width_reg;
  reg is_signed_reg;

  
  reg [2: 0] csr_type_reg;
  reg [31: 0] csr_imm_reg;
  reg [31: 0] csr_data_in_reg;
  reg [11: 0] csr_addr_reg;
  reg [31: 0] src1_reg;
  reg ebreak_reg;

  always@(posedge clk)begin
	if(rst)begin
      pc_sync_reg <= 0;
      pc_reg <= 0;
      alu_reg <= 0;
      pc_src_reg <= 0;
      reg_src_reg <= 0;
      rd_addr_reg <= 0;
      wen_reg <= 0;
      imm_reg <= 0;
      pc_plus_imm_reg <= 0;
      mem_wen_reg <= 0;
      mem_valid_reg <= 0;
      src2_reg <= 0;
      width_reg <= 0;
      is_signed_reg <= 0;
      csr_type_reg <= 0;
      csr_imm_reg <= 0;
      csr_data_in_reg <= 0;
      csr_addr_reg <= 0;
      src1_reg <= 0;
	  ebreak_reg <= 0;
	end
	else begin
	  if(pre_succ)begin
		pc_sync_reg <= pc_sync_in;
		pc_reg <= pc_in;
		alu_reg <= alu;
		pc_src_reg <= pc_src;
		reg_src_reg <= reg_src;
		rd_addr_reg <= rd_addr;
		wen_reg <= wen;
		imm_reg <= imm;
		pc_plus_imm_reg <= pc_plus_imm;
		mem_wen_reg <= mem_wen;
		mem_valid_reg <= mem_valid;
		src2_reg <= src2;
		width_reg <= width;
		is_signed_reg <= is_signed;
		csr_type_reg <= csr_type;
		csr_imm_reg <= csr_imm;
		csr_data_in_reg <= csr_data_in;
		csr_addr_reg <= csr_addr;
		src1_reg <= src1;
		ebreak_reg <= ebreak;
	  end
	end
  end

  assign ebreak_out = ebreak_reg;
  assign awValid = (state == WAIT_READY);
  assign wValid = awValid;

  assign arValid = (state == WAIT_ARREADY);
  assign rReady = (state == RREADY);
  assign bReady = (state == BREADY);
  assign araddr = alu_reg;
  assign awaddr = alu_reg;
  assign wdata = src2_reg << {alu_reg[1: 0], 3'b0};
  assign wstrb = mask;
  assign awlen = 8'b0;
  assign awsize = {1'b0, width_reg};
  assign awburst = `BURST_FIXED;
  assign arlen = 8'b0;
  assign arsize = {1'b0, width_reg};
  assign arburst = `BURST_FIXED;
  assign wlast = (state == WAIT_READY);

  assign ready_pre = (state == IDLE);
  assign pre_succ = ready_pre & valid_pre;
//  assign valid_aft = pre_succ & (~mem_valid | (mem_valid & (state == BREADY | state == RREADY)));
  assign valid_aft = (state == RUN);

  assign pc_sync_out = pc_sync_reg;
  assign pc_out = pc_reg;
  assign alu_out = alu_reg;
  assign pc_src_out = pc_src_reg;
  assign reg_src_out = reg_src_reg;
  assign rd_addr_out = rd_addr_reg;
  assign wen_out = wen_reg;
  assign imm_out = imm_reg;

  assign pc_plus_imm_out = pc_plus_imm_reg;

  assign csr_type_out = csr_type_reg;
  assign csr_imm_out = csr_imm_reg;
  assign csr_data_out = csr_data_in_reg;
  assign csr_addr_out = csr_addr_reg;

  assign src1_out = src1_reg;

  assign mask = (width_reg == `MEM_WORD ? 4'b1111:
	(width_reg == `MEM_HALF ? 4'b11 << alu_reg[1: 0]:
	(width_reg == `MEM_BYTE ? 4'b1  << alu_reg[1: 0] : 4'b0)));
//  reg [31: 0] ifu_wdata;

  reg [31: 0] rdata_buf;
  always@(posedge clk)begin
	if(rValid & rReady)
	  rdata_buf <= lsu_rdata;
  end
  
  always@(*)begin
	if(mem_valid_reg & valid_aft)begin
	  /*
	  integer i;
	  for(i = 0; i < 4; i = i + 1)
		rdata[i * 8 +: 8] = lsu_rdata[(3 - i) * 8 +: 8];
	  */
	  rdata = (rdata_buf >> {alu_reg[1: 0], 3'b0}) & (width_reg == `MEM_WORD ? ~32'b0:
		(width_reg == `MEM_HALF ? 32'hFFFF:
		(width_reg == `MEM_BYTE ? 32'hFF: 32'b0)));
	  rdata = rdata | (width_reg == `MEM_HALF ? {{16{is_signed_reg & rdata[15]}}, 16'b0}:
		(width_reg == `MEM_BYTE ? {{24{is_signed_reg & rdata[7]}}, 8'b0}: 32'b0));
//	  rdata = lsu_rdata;
/*
	  if(mem_wen_reg)begin
		ifu_wdata = src2_reg;
	  end
	  else begin
		ifu_wdata = 32'b0;
	  end
	  */
	end
	else begin
	  rdata = 32'b0;
//	  ifu_wdata = 32'b0;
	end
  end

`ifdef VERILATOR
  always@(posedge clk)begin
	if((rValid && rReady) || (wValid && wReady))
	  lsu_plusOne();
	if(state != IDLE && state != RUN)
	  ls_layplusOne();
  end
  wire [31: 0] addr_diff = arValid ? araddr: awaddr;
  always@(posedge clk)begin
	if(((arValid && arReady) || (awValid && awReady)) && 
	!(
	  (addr_diff >= 32'h0f000000 && addr_diff <= 32'h0fffffff)||
	  (addr_diff >= 32'h20000000 && addr_diff <= 32'h20000fff)||
	  (addr_diff >= 32'h30000000 && addr_diff <= 32'h3fffffff)||
	  (addr_diff >= 32'h80000000 && addr_diff <= 32'h9fffffff)||
	  (addr_diff >= 32'ha0000000 && addr_diff <= 32'hbfffffff)
	))
	  TO_device();
  end
`endif

endmodule
