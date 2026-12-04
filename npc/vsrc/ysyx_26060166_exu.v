`include "global.vh"
`ifdef VERILATOR
  import "DPI-C" function void exu_plusOne();
`endif
module ysyx_26060166_exu(
  input clk,
  input rst,
  input [31: 0] pc_in,
  input [31: 0] pc_sync_in,

  input [31: 0] imm,
  input [31: 0] src1,
  input [31: 0] src2,
  input [3: 0] alu_op,
  input [2: 0] pc_src,
  input [2: 0] reg_src,
  input alu_src,
  input [3: 0] rd_addr,
  input wen,

  input mem_wen,
  input mem_valid,
  input [1: 0] width,
  input is_signed,
  input is_branch,

  input [2: 0] csr_type,
  input [31: 0] csr_imm,
  input [31: 0] csr_data_in,
  input [11: 0] csr_addr,
  input ebreak,

  output [2: 0] csr_type_out,
  output [31: 0] csr_imm_out,
  output [31: 0] csr_data_out,
  output [11: 0] csr_addr_out,
  output [31: 0] src1_out,

  output [31: 0] alu_out,
  output [31: 0] pc_sync_out,
  output [31: 0] pc_out,

  output [2: 0] pc_src_out,
  output [2: 0] reg_src_out,
  output [3: 0] rd_addr_out,
  output wen_out,

  output [31: 0] imm_out,

  output [31: 0] pc_plus_imm,

  output mem_wen_out,
  output mem_valid_out,
  output [31: 0] src2_out,
  output [1: 0] width_out,
  output is_signed_out,
  output ebreak_out,

  input valid_pre,
  output ready_pre,
  output reg valid_aft,
  input ready_aft

);

  wire pre_succ = valid_pre & ready_pre;
  reg state, next_state;

  always@(*)begin
	if(rst)
	  next_state = `IDLE;
	else begin
	  case(state)
		`IDLE: next_state = valid_pre ? `WAIT_READY: `IDLE;
		`WAIT_READY: next_state = ready_aft ? `IDLE: `WAIT_READY;
		default: next_state = `IDLE;
	  endcase
	end
  end

//  assign ready_pre = valid_pre & (state == `IDLE);

  always@(posedge clk)begin
	if(rst)
	  state <= `IDLE;
	else begin
	  state <= next_state;
	end
  end

  assign ready_pre = ~state;
  assign valid_aft = state;

  reg [31: 0] pc_reg;
  reg [31: 0] pc_sync_reg;
  reg [31: 0] imm_reg;
  reg [31: 0] src1_reg;
  reg [31: 0] src2_reg;
  reg [3: 0] alu_op_reg;
  reg [2: 0] pc_src_reg;
  reg [2: 0] reg_src_reg;
  reg alu_src_reg;
  reg [3: 0] rd_addr_reg;
  reg wen_reg;

  reg mem_wen_reg;
  reg mem_valid_reg;
  reg [1: 0] width_reg;
  reg is_signed_reg;
  reg is_branch_reg;

  reg [2: 0] csr_type_reg;
  reg [31: 0] csr_imm_reg;
  reg [31: 0] csr_data_reg;
  reg [11: 0] csr_addr_reg;
  reg ebreak_reg;

  always@(posedge clk)begin
	if(rst)begin
  	  pc_reg<=0;
  	  pc_sync_reg<=0;
	  imm_reg<=0;
 	  src1_reg<=0;
  	  src2_reg<=0;
  	  alu_op_reg<=0;
  	  pc_src_reg<=0;
  	  reg_src_reg<=0;
  	  alu_src_reg<=0;
  	  rd_addr_reg<=0;
  	  wen_reg<=0;
  	  mem_wen_reg<=0;
  	  mem_valid_reg<=0;
  	  width_reg<=0;
  	  is_signed_reg<=0;
  	  is_branch_reg<=0;
  	  csr_type_reg<=0;
  	  csr_imm_reg<=0;
  	  csr_data_reg<=0;
  	  csr_addr_reg<=0;
	  ebreak_reg <= 0;
	end
	else begin
	  if(pre_succ)begin
		pc_reg<=pc_in;
		pc_sync_reg<=pc_sync_in;
		imm_reg<=imm;
		src1_reg<=src1;
		src2_reg<=src2;
		alu_op_reg<=alu_op;
		pc_src_reg<=pc_src;
		reg_src_reg<=reg_src;
		alu_src_reg<=alu_src;
		rd_addr_reg<=rd_addr;
		wen_reg<=wen;
		mem_wen_reg<=mem_wen;
		mem_valid_reg<=mem_valid;
		width_reg<=width;
		is_signed_reg<=is_signed;
		is_branch_reg<=is_branch;
		csr_type_reg<=csr_type;
		csr_imm_reg<=csr_imm;
		csr_data_reg<=csr_data_in;
		csr_addr_reg<=csr_addr;
		ebreak_reg <= ebreak;
	  end
	end
  end


  assign ebreak_out = ebreak_reg;
  assign pc_sync_out = pc_sync_reg;
  assign pc_out = pc_reg;
  assign pc_src_out = pc_src_reg;
  assign reg_src_out = reg_src_reg;
  assign rd_addr_out = rd_addr_reg;
  assign wen_out = wen_reg;
  assign is_signed_out = is_signed_reg;

  assign imm_out = imm_reg;

  assign pc_plus_imm = pc_reg + imm_reg;

  assign mem_wen_out = mem_wen_reg;
  assign mem_valid_out = mem_valid_reg;

  assign src2_out = src2_reg;

  assign width_out = width_reg;


  assign csr_type_out = csr_type_reg;
  assign csr_imm_out = csr_imm_reg;
  assign csr_data_out = csr_data_reg;
  assign csr_addr_out = csr_addr_reg;
  assign src1_out = src1_reg;

  wire zero;
  reg [31: 0] alu_num1;
  reg [31: 0] alu_num2;

  always@(*)begin
	case(csr_type_reg)
	  `CSR_RC: begin
		alu_num1 = ~src1_reg;
		alu_num2 = csr_data_reg;
	  end
	  `CSR_RS: begin
		alu_num1 = src1_reg;
		alu_num2 = csr_data_reg;
	  end
	  `CSR_RCI: begin
		alu_num1 = ~csr_imm_reg;
		alu_num2 = csr_data_reg;
	  end
	  `CSR_RSI: begin
		alu_num1 = csr_imm_reg;
		alu_num2 = csr_data_reg;
	  end
	  default: begin
		alu_num1 = src1_reg;
		alu_num2 = (alu_src_reg == `ALU_IMM ? imm_reg: src2_reg);
	  end
	endcase
  end

  ysyx_26060166_alu alu0(
	.x(alu_num1),
	.y(alu_num2),
	.alu_op(alu_op_reg),
	.z(alu_out),
	.zero(zero),
	.is_signed(is_signed_reg)
  );

`ifdef VERILATOR
  always@(posedge clk)begin
	if(pre_succ && alu_op != `ALU_STOP)
	  exu_plusOne();
  end
`endif

endmodule
