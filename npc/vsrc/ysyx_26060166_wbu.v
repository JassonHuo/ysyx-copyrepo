`ifdef VERILATOR
  import "DPI-C" function void out_done(input npc_done);
  import "DPI-C" function void ebreak();
`endif

`include "global.vh"
module ysyx_26060166_wbu(
  input clk,
  input rst,
  input [31: 0] pc_sync,
  input [31: 0] pc_in,
  input [31: 0] alu,
  input [2: 0] pc_src,
  input [2: 0] reg_src,
  input [3: 0] rd_addr,
  input wen,

  input [31: 0] imm,
  input [31: 0] src1,

  input [31: 0] pc_plus_imm,
  input [31: 0] rdata,

  input [2: 0] csr_type,
  input [31: 0] csr_imm,
  input [31: 0] csr_data_in,
  input [11: 0] csr_addr,
  input ebreak_in,

  output reg csr_en,
  output reg [31: 0] csr_wdata_out,
  output [11: 0] csr_waddr,

  output reg pc_wen,
  output reg [31: 0] pc_dync_out,
  output [3: 0] rd_addr_out,
  output reg [31: 0] wdata_out,
  output wen_out,

  output [31: 0] mepc_out,
  output [31: 0] mcause_out,
  input [31: 0] mtvec_in,
  input [31: 0] mepc_in,

  output yield_csren,

  input reg valid_pre,
  output ready_pre,
  output done
);

  localparam IDLE = 0, DONE = 1;
  reg state, next_state;

  always@(*)begin
    if(rst)
      next_state = `IDLE;
    else begin
      case(state)
        IDLE: next_state = valid_pre ? DONE: IDLE;
        DONE: next_state = IDLE;
        default: next_state = IDLE;
      endcase
    end
  end

  assign ready_pre = ~state;
  assign done = state;

  always@(posedge clk)begin
        if(rst)
          state <= `IDLE;
        else begin
          state <= next_state;
        end
`ifdef VERILATOR
		out_done(done);
`endif
  end

  reg [31: 0] pc_sync_reg;
  reg [31: 0] pc_in_reg;
  reg [31: 0] alu_reg;
  reg [2: 0] pc_src_reg;
  reg [2: 0] reg_src_reg;
  reg [3: 0] rd_addr_reg;
  reg wen_reg;

  reg [31: 0] imm_reg;
  reg [31: 0] src1_reg;

  reg [31: 0] pc_plus_imm_reg;
  reg [31: 0] rdata_reg;

  reg [2: 0] csr_type_reg;
  reg [31: 0] csr_imm_reg;
  reg [31: 0] csr_data_in_reg;
  reg [11: 0] csr_addr_reg;
  reg ebreak_reg;

  always@(posedge clk)begin
	if(rst)begin
      pc_sync_reg <= 0;
      pc_in_reg <= 0;
      alu_reg <= 0;
      pc_src_reg <= 0;
      reg_src_reg <= 0;
      rd_addr_reg <= 0;
      wen_reg <= 0;
      imm_reg <= 0;
      src1_reg <= 0;
      pc_plus_imm_reg <= 0;
      rdata_reg <= 0;
      csr_type_reg <= 0;
      csr_imm_reg <= 0;
      csr_data_in_reg <= 0;
      csr_addr_reg <= 0;
	  ebreak_reg <= 0;
	end
	else begin
	  if(pre_succ)begin
		pc_sync_reg <= pc_sync;
		pc_in_reg <= pc_in;
		alu_reg <= alu;
		pc_src_reg <= pc_src;
		reg_src_reg <= reg_src;
		rd_addr_reg <= rd_addr;
		wen_reg <= wen;
		imm_reg <= imm;
		src1_reg <= src1;
		pc_plus_imm_reg <= pc_plus_imm;
		rdata_reg <= rdata;
		csr_type_reg <= csr_type;
		csr_imm_reg <= csr_imm;
		csr_data_in_reg <= csr_data_in;
		csr_addr_reg <= csr_addr;
		ebreak_reg <= ebreak_in;
	  end
	end
  end

//  (* verilator public_flat_rw *)wire pre_succ;
  wire pre_succ;
  assign pre_succ = ready_pre & valid_pre;

  assign rd_addr_out = rd_addr_reg;
  assign wen_out = wen_reg & done;
//  assign csr_waddr = csr_addr_reg;

  always@(*)begin
	pc_wen = 1'b0;
	csr_en = |csr_type_reg & done;
	yield_csren = 1'b0;
	csr_waddr = csr_addr_reg;
	csr_wdata_out = 32'b0;
	mepc_out = 0;
//	$display("at pc: %08x mepc_out: %08x mepc_in: %08x", pc_in, mepc_out, mepc_in);
	case(pc_src_reg)
	  `PC_NEXT: begin
		pc_dync_out = pc_sync_reg;
		pc_wen = 1'b1;
	  end
	  `PC_JALR: begin
		pc_dync_out = alu_reg;
		pc_wen = 1'b1;
	  end
	  `PC_JAL:begin
		pc_dync_out = pc_plus_imm_reg;
		pc_wen = 1'b1;
	  end
	  `PC_BRANCH:begin
		pc_dync_out = (alu_reg == 32'b1 ? pc_plus_imm_reg: pc_sync_reg);
		pc_wen = 1'b1;
	  end
	  `PC_MTVEC:begin
		pc_dync_out = mtvec_in;
		mepc_out = pc_in_reg;
		mcause_out = 32'd11;
		pc_wen = 1'b1;
		yield_csren = 1'b1 & done;
		csr_waddr = 12'b0;
	  end
	  `PC_MEPC:begin
		pc_dync_out = mepc_in;
		pc_wen = 1'b1;
		csr_waddr = 12'b0;
	  end
	  default: begin
		pc_dync_out = pc_sync_reg;
		pc_wen = 1'b1;
	  end
	endcase

	case(reg_src_reg)
	  `RD_ALU: begin
		wdata_out = alu_reg;
	  end
	  `RD_PC: begin
		wdata_out = pc_sync_reg;
	  end
	  `RD_IMM: begin
		wdata_out = imm_reg;
	  end
	  `RD_MEM: begin
		wdata_out = rdata_reg;
	  end
	  `RD_AUIPC:begin
		wdata_out = pc_plus_imm_reg;
	  end
	  `RD_CSR:begin
		wdata_out = csr_data_in_reg;
	  end
	  default:begin
		wdata_out = 32'b0;
	  end
	endcase

	case(csr_type_reg)
	  `CSR_RW: begin
		csr_wdata_out = src1_reg;
	  end
	  `CSR_RWI: begin
		csr_wdata_out = csr_imm_reg;
	  end
	  `CSR_RC: begin
		csr_wdata_out = alu_reg;
	  end
	  `CSR_RCI: begin
		csr_wdata_out = alu_reg;
	  end
	  `CSR_RS: begin
		csr_wdata_out = alu_reg;
	  end
	  `CSR_RSI: begin
		csr_wdata_out = alu_reg;
	  end
	endcase
  end

`ifdef VERILATOR
  always@(posedge clk)begin
	if(state && ebreak_reg)
	  ebreak();
  end
`endif


endmodule
