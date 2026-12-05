module ysyx_26060166(
  input clock,
  input reset,
  input io_interrupt,
  input io_master_awready,
  output io_master_awvalid,
  output [31:0] io_master_awaddr,
  output [3:0] io_master_awid,
  output [7:0] io_master_awlen,
  output [2:0] io_master_awsize,
  output [1:0] io_master_awburst,
  input io_master_wready,
  output io_master_wvalid,
  output [31:0]io_master_wdata,
  output [3:0] io_master_wstrb,
  output io_master_wlast,
  output io_master_bready,
  input io_master_bvalid,
  input  [1:0] io_master_bresp,
  input  [3:0] io_master_bid ,
  input io_master_arready,
  output io_master_arvalid,
  output [31:0] io_master_araddr,
  output [3:0] io_master_arid,
  output [7:0] io_master_arlen,
  output [2:0] io_master_arsize,
  output [1:0] io_master_arburst,
  output io_master_rready,
  input io_master_rvalid,
  input [1:0] io_master_rresp,
  input [31:0] io_master_rdata,
  input io_master_rlast,
  input [3:0] io_master_rid,

  output io_slave_awready,
  input io_slave_awvalid,
  input [31:0] io_slave_awaddr,
  input [3:0] io_slave_awid,
  input [7:0] io_slave_awlen,
  input [2:0] io_slave_awsize,
  input [1:0] io_slave_awburst,
  output io_slave_wready,
  input  io_slave_wvalid,
  input [31:0] io_slave_wdata,
  input [3:0] io_slave_wstrb,
  input  io_slave_wlast,
  input  io_slave_bready,
  output io_slave_bvalid,
  output [1:0] io_slave_bresp,
  output [3:0] io_slave_bid,
  output io_slave_arready,
  input  io_slave_arvalid,
  input [31:0] io_slave_araddr,
  input [3:0] io_slave_arid,
  input [7:0] io_slave_arlen,
  input [2:0] io_slave_arsize,
  input [1:0] io_slave_arburst,
  input  io_slave_rready,
  output io_slave_rvalid,
  output [1:0] io_slave_rresp,
  output [31:0] io_slave_rdata,
  output io_slave_rlast,
  output [3:0] io_slave_rid
);

  wire pc_en_wb_ifu;
  wire [31: 0] pc_wb_ifu;
  wire [31: 0] pc_pc_ifu;
  wire [31: 0] pc_sync_pc_ifu;
  wire [31: 0] inst_ifu_idu;
  wire [31: 0] pc_sync_ifu_idu;
  wire [31: 0] pc_ifu_idu;

  wire [31: 0] imm_idu_exu;
  wire [31: 0] src1_idu_exu;
  wire [31: 0] src2_idu_exu;
  wire [3: 0] alu_op_idu_exu;
  wire [2: 0] pc_src_idu_exu;
  wire [2: 0] reg_src_idu_exu;
  wire alu_src_idu_exu;
  wire [3: 0] rd_addr_idu_exu;
  wire wen_idu_exu;

  wire [3: 0] raddr1_idu_gpr;
  wire [3: 0] raddr2_idu_gpr;
  wire [31: 0] rdata1_gpr_idu;
  wire [31: 0] rdata2_gpr_idu;

  wire [31: 0] pc_idu_exu;
  wire [31: 0] pc_sync_idu_exu;

  wire [31: 0] wdata_wbu_gpr;
  wire [3: 0] waddr_wbu_gpr;
  wire [3: 0] raddr1_wbu_gpr;
  wire [3: 0] raddr2_wbu_gpr;
  wire [31: 0] rdata_gpr_idu;
  wire wen_wb_gpr;

  wire [31: 0] alu_exu_lsu;
  wire [31: 0] pc_sync_exu_lsu;
  wire [31: 0] pc_exu_lsu;
  wire [2: 0] pc_src_exu_lsu;
  wire [2: 0] reg_src_exu_lsu;
  wire [3: 0] rd_addr_exu_lsu;
  wire wen_exu_lsu;
  wire [31: 0] imm_exu_lsu;

  wire [31: 0] pc_sync_lsu_wbu;
  wire [31: 0] pc_lsu_wbu;
  wire [31: 0] alu_lsu_wbu;
  wire [2: 0] pc_src_lsu_wbu;
  wire [2: 0] reg_src_lsu_wbu;
  wire [3: 0] rd_addr_lsu_wbu;
  wire wen_lsu_wbu;
  wire [31: 0] imm_lsu_wbu;

  wire [31: 0] pc_imm_exu_lsu;
  wire [31: 0] pc_imm_lsu_wbu;

  wire mem_wen_idu_exu;
  wire mem_wen_exu_lsu;

  wire mem_valid_idu_exu;
  wire mem_valid_exu_lsu;
  wire [31: 0] rdata_lsu_wbu;
  wire [31: 0] src2_exu_lsu;

  wire [1: 0] width_idu_exu;
  wire [1: 0] width_exu_lsu;
  wire is_signed_idu_exu;
  wire is_branch_idu_exu;
  wire is_signed_exu_lsu;

  wire [31: 0] csr_data_csr_idu;
  wire [2: 0] csr_type_idu_exu;
  wire [11: 0] csr_addr_iduout;
  wire [31: 0] csr_imm_idu_exu;
  wire [31: 0] csr_data_idu_exu;
  
  wire [2: 0] csr_type_exu_lsu;
  wire [31: 0] csr_imm_exu_lsu;
  wire [31: 0] csr_data_exu_lsu;
  wire [11: 0] csr_addr_exu_lsu;
  wire [31: 0] src1_exu_lsu;

  wire [2: 0] csr_type_lsu_wbu;
  wire [31: 0] csr_imm_lsu_wbu;
  wire [31: 0] csr_data_lsu_wbu;
  wire [11: 0] csr_addr_lsu_wbu;
  wire [31: 0] src1_lsu_wbu;
  
  wire csr_en_wbu_csr;
  wire [31: 0] csr_wdata_wbu_csr;
  wire [11: 0] csr_waddr_wbu_csr;
  wire [31: 0] mepc_wbu_csr;
  wire [31: 0] mcause_wbu_csr;
  wire [31: 0] mtvec_csr_wbu;
  wire [31: 0] mepc_csr_wbu;

  wire yield_csren_wbu_csr;
  wire valid_ifu_idu;
  wire valid_idu_exu;
  wire valid_exu_lsu;
  wire valid_lsu_wbu;
  wire ready_idu_ifu;
  wire ready_exu_idu;
  wire ready_lsu_exu;
  wire ready_wbu_lsu;
  wire done_wbu_ifu;
  wire [3: 0] arid_ifu_icache;
  wire [7: 0] arlen_ifu_icache;
  wire [2: 0] arsize_ifu_icache;
  wire [1: 0] arburst_ifu_icache;
  wire rlast_icache_ifu;
  wire [3: 0] rid_icache_ifu;

  wire arValid_ifu_icache;
  wire arReady_icache_ifu;
  wire [31: 0] araddr_ifu_icache;
  wire rReady_ifu_icache;
  wire rValid_icache_ifu;
  wire [31: 0] rdata_icache_ifu;
  wire [1: 0] rresp_icache_ifu;

  wire arReady_icache_xbar;
  wire arValid_icache_xbar;
  wire [31:0] araddr_icache_xbar;
  wire [3:0] arid_icache_xbar;
  wire [7:0] arlen_icache_xbar;
  wire [2:0] arsize_icache_xbar;
  wire [1:0] arburst_icache_xbar;
  wire rReady_icache_xbar;
  wire rValid_icache_xbar;
  wire [1:0] rresp_icache_xbar;
  wire [31:0] rdata_icache_xbar;
  wire rlast_icache_xbar;
  wire [3:0] rid_icache_xbar;
  
  wire arValid_lsu_xbar;
  wire arReady_xbar_lsu;
  wire [31: 0] araddr_lsu_xbar;
  wire rReady_lsu_xbar;
  wire rValid_xbar_lsu;
  wire [31: 0] rdata_xbar_lsu;
  wire [1: 0] rresp_xbar_lsu;
  wire [31: 0] awaddr_lsu_xbar;
  wire awValid_lsu_xbar;
  wire awReady_xbar_lsu;
  wire [31: 0] wdata_lsu_xbar;
  wire [3: 0] wstrb_lsu_xbar;
  wire wValid_lsu_xbar;
  wire wReady_xbar_lsu;
  wire [1: 0] bresp_xbar_lsu;
  wire bValid_xbar_lsu;
  wire bReady_lsu_xbar;
  wire [3: 0] rid_xbar_lsu;
  wire rlast_xbar_lsu;
  wire [1: 0] arburst_lsu_xbar;
  wire [2: 0] arsize_lsu_xbar;
  wire [7: 0] arlen_lsu_xbar;
  wire [3: 0] arid_lsu_xbar;
  wire [3: 0] bid_xbar_lsu;
  wire wlast_lsu_xbar;
  wire [1: 0] awburst_lsu_xbar;
  wire [2: 0] awsize_lsu_xbar;
  wire [7: 0] awlen_lsu_xbar;
  wire [3: 0] awid_lsu_xbar;

  wire arValid_xbar_clint;
  wire arReady_clint_xbar;
  wire [31: 0] araddr_xbar_clint;
  wire rReady_xbar_clint;
  wire rValid_clint_xbar;
  wire [31: 0] rdata_clint_xbar;
  wire [1: 0] rresp_clint_xbar;
  wire [31: 0] awaddr_xbar_clint;
  wire awValid_xbar_clint;
  wire awReady_clint_xbar;
  wire [31: 0] wdata_xbar_clint;
  wire [3: 0] wstrb_xbar_clint;
  wire wValid_xbar_clint;
  wire wReady_clint_xbar;
  wire [1: 0] bresp_clint_xbar;
  wire bValid_clint_xbar;
  wire bReady_xbar_clint;
  wire [3: 0] awid_clint_xbar;
  wire [7: 0] awlen_clint_xbar;
  wire [2: 0] awsize_clint_xbar;
  wire [1: 0] awburst_clint_xbar;
  wire wlast_clint_xbar;
  wire [3: 0] bid_xbar_clint;
  wire [3: 0] arid_clint_xbar;
  wire [7: 0] arlen_clint_xbar;
  wire [2: 0] arsize_clint_xbar;
  wire [1: 0] arburst_clint_xbar;
  wire rlast_xbar_clint;
  wire [3: 0] rid_xbar_clint;

  wire ebreak_idu_exu;
  wire ebreak_exu_lsu;
  wire ebreak_lsu_wbu;

  ysyx_26060166_clint clint0(
	.clk(clock),
  	.arValid(arValid_xbar_clint),
  	.arReady(arReady_clint_xbar),
  	.araddr(araddr_xbar_clint),
	.rReady(rReady_xbar_clint),
	.rValid(rValid_clint_xbar),
  	.rdata(rdata_clint_xbar),
	.rresp(rresp_clint_xbar),
	.awaddr(awaddr_xbar_clint),
	.awValid(awValid_xbar_clint),
	.awReady(awReady_clint_xbar),
  	.wdata(wdata_xbar_clint),
  	.wstrb(wstrb_xbar_clint),
	.wValid(wValid_xbar_clint),
	.wReady(wReady_clint_xbar),
	.bresp(bresp_clint_xbar),
	.bValid(bValid_clint_xbar),
	.bReady(bReady_xbar_clint),

	.awid(awid_clint_xbar),
	.awlen(awlen_clint_xbar),
	.awsize(awsize_clint_xbar),
	.awburst(awburst_clint_xbar),
	.wlast(wlast_clint_xbar),
	.bid (bid_xbar_clint),
	.arid(arid_clint_xbar),
	.arlen(arlen_clint_xbar),
	.arsize(arsize_clint_xbar),
	.arburst(arburst_clint_xbar),
	.rlast(rlast_xbar_clint),
	.rid(rid_xbar_clint)
  );

  /*
  uart uart0(
	.clk(clock),
  	.arValid(arValid_xbar_uart),
  	.arReady(arReady_uart_xbar),
  	.araddr(araddr_xbar_uart),
	.rReady(rReady_xbar_uart),//
	.rValid(rValid_uart_xbar),//
  	.rdata(rdata_uart_xbar),
	.rresp(rresp_uart_xbar),
	.awaddr(awaddr_xbar_uart),
	.awValid(awValid_xbar_uart),
	.awReady(awReady_uart_xbar),
  	.wdata(wdata_xbar_uart),
  	.wstrb(wstrb_xbar_uart),
	.wValid(wValid_xbar_uart),
	.wReady(wReady_uart_xbar),
	.bresp(bresp_uart_xbar),
	.bValid(bValid_uart_xbar),
	.bReady(bReady_xbar_uart)
  );

  memory mem0(
	.clk(clock),
	.arValid(arValid_xbar_mem),
	.arReady(arReady_mem_xbar),
	.araddr(araddr_xbar_mem),
	.rdata(rdata_mem_xbar),
	.rresp(rresp_mem_xbar),
	.rValid(rValid_mem_xbar),
	.rReady(rReady_xbar_mem),
	.awaddr(awaddr_xbar_mem),
	.awValid(awValid_xbar_mem),
	.awReady(awReady_mem_xbar),
	.wdata(wdata_xbar_mem),
	.wstrb(wstrb_xbar_mem),
	.wValid(wValid_xbar_mem),
	.wReady(wReady_mem_xbar),
	.bresp(bresp_mem_xbar),
	.bValid(bValid_mem_xbar),
	.bReady(bReady_xbar_mem)
  );
  */
  wire io_master_awReady_xbar_bridge;
  wire  io_master_awValid_xbar_bridge;
  wire  [31:0] io_master_awaddr_xbar_bridge;
  wire [3:0] io_master_awid_xbar_bridge;
  wire [7:0] io_master_awlen_xbar_bridge;
  wire [2:0] io_master_awsize_xbar_bridge;
  wire [1:0] io_master_awburst_xbar_bridge;
  wire io_master_wReady_xbar_bridge;
  wire io_master_wValid_xbar_bridge;
  wire  [31:0]io_master_wdata_xbar_bridge;
  wire  [3:0] io_master_wstrb_xbar_bridge;
  wire io_master_wlast_xbar_bridge;
  wire io_master_bReady_xbar_bridge;
  wire io_master_bValid_xbar_bridge;
  wire  [1:0] io_master_bresp_xbar_bridge;
  wire  [3:0] io_master_bid_xbar_bridge;
  wire io_master_arReady_xbar_bridge;
  wire io_master_arValid_xbar_bridge;
  wire [31:0] io_master_araddr_xbar_bridge;
  wire [3:0] io_master_arid_xbar_bridge;
  wire [7:0] io_master_arlen_xbar_bridge;
  wire [2:0] io_master_arsize_xbar_bridge;
  wire [1:0] io_master_arburst_xbar_bridge;
  wire io_master_rReady_xbar_bridge;
  wire io_master_rValid_xbar_bridge;
  wire [1:0] io_master_rresp_xbar_bridge;
  wire [31:0] io_master_rdata_xbar_bridge;
  wire io_master_rlast_xbar_bridge;
  wire [3:0] io_master_rid_xbar_bridge;

  ysyx_26060166_bridge bridge0(
	.clk(clock),
	.rst(reset),
	.io_master_awReady(io_master_awReady_xbar_bridge),
	.io_master_awValid(io_master_awValid_xbar_bridge),
	.io_master_awaddr(io_master_awaddr_xbar_bridge),
	.io_master_awid(io_master_awid_xbar_bridge),
	.io_master_awlen(io_master_awlen_xbar_bridge),
	.io_master_awsize(io_master_awsize_xbar_bridge),
	.io_master_awburst(io_master_awburst_xbar_bridge),
	.io_master_wReady(io_master_wReady_xbar_bridge),
	.io_master_wValid(io_master_wValid_xbar_bridge),
	.io_master_wdata(io_master_wdata_xbar_bridge),
	.io_master_wstrb(io_master_wstrb_xbar_bridge),
	.io_master_wlast(io_master_wlast_xbar_bridge),
	.io_master_bReady(io_master_bReady_xbar_bridge),
	.io_master_bValid(io_master_bValid_xbar_bridge),
	.io_master_bresp(io_master_bresp_xbar_bridge),
	.io_master_bid (io_master_bid_xbar_bridge),
	.io_master_arReady(io_master_arReady_xbar_bridge),
	.io_master_arValid(io_master_arValid_xbar_bridge),
	.io_master_araddr(io_master_araddr_xbar_bridge),
	.io_master_arid(io_master_arid_xbar_bridge),
	.io_master_arlen(io_master_arlen_xbar_bridge),
	.io_master_arsize(io_master_arsize_xbar_bridge),
	.io_master_arburst(io_master_arburst_xbar_bridge),
	.io_master_rReady(io_master_rReady_xbar_bridge),
	.io_master_rValid(io_master_rValid_xbar_bridge),
	.io_master_rresp(io_master_rresp_xbar_bridge),
	.io_master_rdata(io_master_rdata_xbar_bridge),
	.io_master_rlast(io_master_rlast_xbar_bridge),
	.io_master_rid(io_master_rid_xbar_bridge),
  
	.io_master_awReady_o(io_master_awready),
	.io_master_awValid_o(io_master_awvalid),
	.io_master_awaddr_o(io_master_awaddr),
	.io_master_awid_o(io_master_awid),
	.io_master_awlen_o(io_master_awlen),
	.io_master_awsize_o(io_master_awsize),
	.io_master_awburst_o(io_master_awburst),
	.io_master_wReady_o(io_master_wready),
	.io_master_wValid_o(io_master_wvalid),
	.io_master_wdata_o(io_master_wdata),
	.io_master_wstrb_o(io_master_wstrb),
	.io_master_wlast_o(io_master_wlast),
	.io_master_bReady_o(io_master_bready),
	.io_master_bValid_o(io_master_bvalid),
	.io_master_bresp_o(io_master_bresp),
	.io_master_bid_o(io_master_bid),
	.io_master_arReady_o(io_master_arready),
	.io_master_arValid_o(io_master_arvalid),
	.io_master_araddr_o(io_master_araddr),
	.io_master_arid_o(io_master_arid),
	.io_master_arlen_o(io_master_arlen),
	.io_master_arsize_o(io_master_arsize),
	.io_master_arburst_o(io_master_arburst),
	.io_master_rReady_o(io_master_rready),
	.io_master_rValid_o(io_master_rvalid),
	.io_master_rresp_o(io_master_rresp),
	.io_master_rdata_o(io_master_rdata),
	.io_master_rlast_o(io_master_rlast),
	.io_master_rid_o(io_master_rid)
  );

  ysyx_26060166_xbar xbar0(
	.clk(clock),
  	.ifu_arValid(arValid_icache_xbar),
  	.ifu_arReady(arReady_icache_xbar),
  	.ifu_araddr(araddr_icache_xbar),
  	.ifu_rReady(rReady_icache_xbar),
  	.ifu_rValid(rValid_icache_xbar),
  	.ifu_rdata(rdata_icache_xbar),
	.ifu_rresp(rresp_icache_xbar),
	.ifu_arid(arid_icache_xbar),
	.ifu_arlen(arlen_icache_xbar),
	.ifu_arsize(arsize_icache_xbar),
	.ifu_arburst(arburst_icache_xbar),
	.ifu_rlast(rlast_icache_xbar),
    .ifu_rid(rid_icache_xbar),

  	.lsu_arValid(arValid_lsu_xbar),
  	.lsu_arReady(arReady_xbar_lsu),
  	.lsu_araddr(araddr_lsu_xbar),
	.lsu_rReady(rReady_lsu_xbar),
	.lsu_rValid(rValid_xbar_lsu),
	.lsu_rdata(rdata_xbar_lsu),
	.lsu_rresp(rresp_xbar_lsu),
	.lsu_awaddr(awaddr_lsu_xbar),
	.lsu_awValid(awValid_lsu_xbar),
	.lsu_awReady(awReady_xbar_lsu),
	.lsu_wdata(wdata_lsu_xbar),
	.lsu_wstrb(wstrb_lsu_xbar),
	.lsu_wValid(wValid_lsu_xbar),
	.lsu_wReady(wReady_xbar_lsu),
	.lsu_bresp(bresp_xbar_lsu),
	.lsu_bValid(bValid_xbar_lsu),
	.lsu_bReady(bReady_lsu_xbar),

	.lsu_awid(awid_lsu_xbar),
	.lsu_awlen(awlen_lsu_xbar),
	.lsu_awsize(awsize_lsu_xbar),
	.lsu_awburst(awburst_lsu_xbar),
	.lsu_wlast(wlast_lsu_xbar),
	.lsu_bid(bid_xbar_lsu),
	.lsu_arid(arid_lsu_xbar),
	.lsu_arlen(arlen_lsu_xbar),
	.lsu_arsize(arsize_lsu_xbar),
	.lsu_arburst(arburst_lsu_xbar),
	.lsu_rlast(rlast_xbar_lsu),
	.lsu_rid(rid_xbar_lsu),

	.io_master_awReady(io_master_awReady_xbar_bridge),
	.io_master_awValid(io_master_awValid_xbar_bridge),
	.io_master_awaddr(io_master_awaddr_xbar_bridge),
	.io_master_awid(io_master_awid_xbar_bridge),
	.io_master_awlen(io_master_awlen_xbar_bridge),
	.io_master_awsize(io_master_awsize_xbar_bridge),
	.io_master_awburst(io_master_awburst_xbar_bridge),
	.io_master_wReady(io_master_wReady_xbar_bridge),
	.io_master_wValid(io_master_wValid_xbar_bridge),
	.io_master_wdata(io_master_wdata_xbar_bridge),
	.io_master_wstrb(io_master_wstrb_xbar_bridge),
	.io_master_wlast(io_master_wlast_xbar_bridge),
	.io_master_bReady(io_master_bReady_xbar_bridge),
	.io_master_bValid(io_master_bValid_xbar_bridge),
	.io_master_bresp(io_master_bresp_xbar_bridge),
	.io_master_bid (io_master_bid_xbar_bridge ),
	.io_master_arReady(io_master_arReady_xbar_bridge),
	.io_master_arValid(io_master_arValid_xbar_bridge),
	.io_master_araddr(io_master_araddr_xbar_bridge),
	.io_master_arid(io_master_arid_xbar_bridge),
	.io_master_arlen(io_master_arlen_xbar_bridge),
	.io_master_arsize(io_master_arsize_xbar_bridge),
	.io_master_arburst(io_master_arburst_xbar_bridge),
	.io_master_rReady(io_master_rReady_xbar_bridge),
	.io_master_rValid(io_master_rValid_xbar_bridge),
	.io_master_rresp(io_master_rresp_xbar_bridge),
	.io_master_rdata(io_master_rdata_xbar_bridge),
	.io_master_rlast(io_master_rlast_xbar_bridge),
	.io_master_rid(io_master_rid_xbar_bridge),

  	.clint_arValid(arValid_xbar_clint),
  	.clint_arReady(arReady_clint_xbar),
  	.clint_araddr(araddr_xbar_clint),
	.clint_rReady(rReady_xbar_clint),
	.clint_rValid(rValid_clint_xbar),
  	.clint_rdata(rdata_clint_xbar),
	.clint_rresp(rresp_clint_xbar),
	.clint_awaddr(awaddr_xbar_clint),
	.clint_awValid(awValid_xbar_clint),
	.clint_awReady(awReady_clint_xbar),
  	.clint_wdata(wdata_xbar_clint),
  	.clint_wstrb(wstrb_xbar_clint),
	.clint_wValid(wValid_xbar_clint),
	.clint_wReady(wReady_clint_xbar),
	.clint_bresp(bresp_clint_xbar),
	.clint_bValid(bValid_clint_xbar),
	.clint_bReady(bReady_xbar_clint),

	.clint_awid(awid_clint_xbar),
	.clint_awlen(awlen_clint_xbar),
	.clint_awsize(awsize_clint_xbar),
	.clint_awburst(awburst_clint_xbar),
	.clint_wlast(wlast_clint_xbar),
	.clint_bid (bid_xbar_clint),
	.clint_arid(arid_clint_xbar),
	.clint_arlen(arlen_clint_xbar),
	.clint_arsize(arsize_clint_xbar),
	.clint_arburst(arburst_clint_xbar),
	.clint_rlast(rlast_xbar_clint),
	.clint_rid(rid_xbar_clint)
  );

  ysyx_26060166_ifu ifu0(
	.clk(clock),
	.rst(reset),
	.pc_in(pc_wb_ifu),
	.pc_en(pc_en_wb_ifu),
	.inst_out(inst_ifu_idu),
	.valid(valid_ifu_idu),
	.ready(ready_idu_ifu),
	.pc_sync_out(pc_sync_ifu_idu),
	.pc_out(pc_ifu_idu),
	.done(done_wbu_ifu),

  	.arValid(arValid_ifu_icache),
  	.arReady(arReady_icache_ifu),
  	.araddr(araddr_ifu_icache),
  	.rReady(rReady_ifu_icache),
  	.rValid(rValid_icache_ifu),
  	.rdata(rdata_icache_ifu),
	.rresp(rresp_icache_ifu),

	.arid(arid_ifu_icache),
	.arlen(arlen_ifu_icache),
	.arsize(arsize_ifu_icache),
	.arburst(arburst_ifu_icache),
	.rlast(rlast_icache_ifu),
	.rid(rid_icache_ifu)
  );


  ysyx_26060166_icache icache0(
    .clk(clock),
    .rst(reset),
    .arReady_i(arReady_icache_ifu),
    .arValid_i(arValid_ifu_icache),
    .araddr_i(araddr_ifu_icache),
    .arid_i(arid_ifu_icache),
    .arlen_i(arlen_ifu_icache),
    .arsize_i(arsize_ifu_icache),
    .arburst_i(arburst_ifu_icache),
    .rReady_i(rReady_ifu_icache),
    .rValid_i(rValid_icache_ifu),
    .rresp_i(rresp_icache_ifu),
    .rdata_i(rdata_icache_ifu),
    .rlast_i(rlast_icache_ifu),
    .rid_i(rid_icache_ifu),

    .arReady_o(arReady_icache_xbar),
    .arValid_o(arValid_icache_xbar),
    .araddr_o(araddr_icache_xbar),
    .arid_o(arid_icache_xbar),
    .arlen_o(arlen_icache_xbar),
    .arsize_o(arsize_icache_xbar),
    .arburst_o(arburst_icache_xbar),
    .rReady_o(rReady_icache_xbar),
    .rValid_o(rValid_icache_xbar),
    .rresp_o(rresp_icache_xbar),
    .rdata_o(rdata_icache_xbar),
    .rlast_o(rlast_icache_xbar),
    .rid_o(rid_icache_xbar)
  );

  ysyx_26060166_idu idu0(
	.clk(clock),
	.rst(reset),
	.inst_in(inst_ifu_idu),
	.pc_in(pc_ifu_idu),
	.pc_sync_in(pc_sync_ifu_idu),

	.imm(imm_idu_exu),
	.src1(src1_idu_exu),
	.src2(src2_idu_exu),
	.alu_op(alu_op_idu_exu),
	.pc_src(pc_src_idu_exu),
	.reg_src(reg_src_idu_exu),
	.alu_src(alu_src_idu_exu),
	.rd_addr(rd_addr_idu_exu),
	.wen(wen_idu_exu),
	.is_signed(is_signed_idu_exu),
	.is_branch(is_branch_idu_exu),

	.raddr1(raddr1_idu_gpr),
	.raddr2(raddr2_idu_gpr),
	.rdata1(rdata1_gpr_idu),
	.rdata2(rdata2_gpr_idu),

	.pc_out(pc_idu_exu),
	.pc_sync_out(pc_sync_idu_exu),

	.mem_wen(mem_wen_idu_exu),
	.mem_valid(mem_valid_idu_exu),
	.width(width_idu_exu),

	.csr_data_in(csr_data_csr_idu),
	.csr_type(csr_type_idu_exu),
	.csr_addr(csr_addr_iduout),
	.csr_imm(csr_imm_idu_exu),
	.csr_data_out(csr_data_idu_exu),
	.valid_pre(valid_ifu_idu),
	.ready_pre(ready_idu_ifu),
	.valid_aft(valid_idu_exu),
	.ready_aft(ready_exu_idu),
	.ebreak(ebreak_idu_exu)
  );

  ysyx_26060166_gpr gpr0(
	.clk(clock),
	.wdata(wdata_wbu_gpr),
	.waddr(waddr_wbu_gpr),
	.raddr1(raddr1_idu_gpr),
	.raddr2(raddr2_idu_gpr),
	.rdata1(rdata1_gpr_idu),
	.rdata2(rdata2_gpr_idu),
	.wen(wen_wb_gpr)
  );

  ysyx_26060166_exu exu0(
	.clk(clock),
	.rst(reset),
	.pc_in(pc_idu_exu),
	.pc_sync_in(pc_sync_idu_exu),
	.imm(imm_idu_exu),
	.src1(src1_idu_exu),
	.src2(src2_idu_exu),
	.alu_op(alu_op_idu_exu),
	.pc_src(pc_src_idu_exu),
	.reg_src(reg_src_idu_exu),
	.alu_src(alu_src_idu_exu),
	.rd_addr(rd_addr_idu_exu),
	.wen(wen_idu_exu),
	.alu_out(alu_exu_lsu),
	.pc_sync_out(pc_sync_exu_lsu),
	.pc_out(pc_exu_lsu),
	.pc_src_out(pc_src_exu_lsu),
	.reg_src_out(reg_src_exu_lsu),
	.rd_addr_out(rd_addr_exu_lsu),
	.wen_out(wen_exu_lsu),
	.imm_out(imm_exu_lsu),
	.pc_plus_imm(pc_imm_exu_lsu),
	.mem_wen(mem_wen_idu_exu),
	.mem_wen_out(mem_wen_exu_lsu),
	.mem_valid(mem_valid_idu_exu),
	.mem_valid_out(mem_valid_exu_lsu),
	.src2_out(src2_exu_lsu),
	.width(width_idu_exu),
	.width_out(width_exu_lsu),
	.is_signed(is_signed_idu_exu),
	.is_branch(is_branch_idu_exu),
	.is_signed_out(is_signed_exu_lsu),

	.csr_type(csr_type_idu_exu),
	.csr_imm(csr_imm_idu_exu),
	.csr_data_in(csr_data_idu_exu),
	.csr_addr(csr_addr_iduout),

	.csr_type_out(csr_type_exu_lsu),
	.csr_imm_out(csr_imm_exu_lsu),
	.csr_data_out(csr_data_exu_lsu),
	.csr_addr_out(csr_addr_exu_lsu),
	.src1_out(src1_exu_lsu),

	.valid_pre(valid_idu_exu),
	.ready_pre(ready_exu_idu),
	.valid_aft(valid_exu_lsu),
	.ready_aft(ready_lsu_exu),

	.ebreak(ebreak_idu_exu),
	.ebreak_out(ebreak_exu_lsu)
  );

  ysyx_26060166_lsu lsu0(
	.clk(clock),
	.rst(reset),
	.pc_sync_in(pc_sync_exu_lsu),
	.pc_in(pc_exu_lsu),
	.alu(alu_exu_lsu),
	.pc_src(pc_src_exu_lsu),
	.reg_src(reg_src_exu_lsu),
	.rd_addr(rd_addr_exu_lsu),
	.wen(wen_exu_lsu),
	.imm(imm_exu_lsu),
	.pc_plus_imm(pc_imm_exu_lsu),
	.pc_sync_out(pc_sync_lsu_wbu),
	.pc_out(pc_lsu_wbu),
	.alu_out(alu_lsu_wbu),
	.pc_src_out(pc_src_lsu_wbu),
	.reg_src_out(reg_src_lsu_wbu),
	.rd_addr_out(rd_addr_lsu_wbu),
	.wen_out(wen_lsu_wbu),
	.imm_out(imm_lsu_wbu),
	.pc_plus_imm_out(pc_imm_lsu_wbu),
	.mem_wen(mem_wen_exu_lsu),
	.mem_valid(mem_valid_exu_lsu),
	.rdata(rdata_lsu_wbu),
	.src2(src2_exu_lsu),
	.width(width_exu_lsu),
	.is_signed(is_signed_exu_lsu),

	.csr_type(csr_type_exu_lsu),
	.csr_imm(csr_imm_exu_lsu),
	.csr_data_in(csr_data_exu_lsu),
	.csr_addr(csr_addr_exu_lsu),
	.src1(src1_exu_lsu),

	.csr_type_out(csr_type_lsu_wbu),
	.csr_imm_out(csr_imm_lsu_wbu),
	.csr_data_out(csr_data_lsu_wbu),
	.csr_addr_out(csr_addr_lsu_wbu),
	.src1_out(src1_lsu_wbu),

	.valid_pre(valid_exu_lsu),
	.ready_pre(ready_lsu_exu),
	.valid_aft(valid_lsu_wbu),
	.ready_aft(ready_wbu_lsu),

	.awReady(awReady_xbar_lsu),
	.awValid(awValid_lsu_xbar),
	.awaddr(awaddr_lsu_xbar),
	.awid(awid_lsu_xbar),
	.awlen(awlen_lsu_xbar),
	.awsize(awsize_lsu_xbar),
	.awburst(awburst_lsu_xbar),
	.wReady(wReady_xbar_lsu),
	.wValid(wValid_lsu_xbar),
	.wdata(wdata_lsu_xbar),
	.wstrb(wstrb_lsu_xbar),
	.wlast(wlast_lsu_xbar),
	.bReady(bReady_lsu_xbar),
	.bValid(bValid_xbar_lsu),
	.bresp(bresp_xbar_lsu),
	.bid (bid_xbar_lsu),
	.arReady(arReady_xbar_lsu),
	.arValid(arValid_lsu_xbar),
	.araddr(araddr_lsu_xbar),
	.arid(arid_lsu_xbar),
	.arlen(arlen_lsu_xbar),
	.arsize(arsize_lsu_xbar),
	.arburst(arburst_lsu_xbar),
	.rReady(rReady_lsu_xbar),
	.rValid(rValid_xbar_lsu),
	.rresp(rresp_xbar_lsu),
	.lsu_rdata(rdata_xbar_lsu),
	.rlast(rlast_xbar_lsu),
	.rid(rid_xbar_lsu),

	.ebreak(ebreak_exu_lsu),
	.ebreak_out(ebreak_lsu_wbu)
  );

  ysyx_26060166_wbu wbu0(
	.clk(clock),
	.rst(reset),
	.pc_sync(pc_sync_lsu_wbu),
	.pc_in(pc_lsu_wbu),
	.alu(alu_lsu_wbu),
	.pc_src(pc_src_lsu_wbu),
	.reg_src(reg_src_lsu_wbu),
	.rd_addr(rd_addr_lsu_wbu),
	.wen(wen_lsu_wbu),
	.imm(imm_lsu_wbu),
	.pc_plus_imm(pc_imm_lsu_wbu),
	.pc_wen(pc_en_wb_ifu),
	.done(done_wbu_ifu),
	.pc_dync_out(pc_wb_ifu),
	.rd_addr_out(waddr_wbu_gpr),
	.wdata_out(wdata_wbu_gpr),
	.wen_out(wen_wb_gpr),
	.rdata(rdata_lsu_wbu),

	.csr_type(csr_type_lsu_wbu),
	.csr_imm(csr_imm_lsu_wbu),
	.csr_data_in(csr_data_lsu_wbu),
	.csr_addr(csr_addr_lsu_wbu),
	.src1(src1_lsu_wbu),
	.csr_en(csr_en_wbu_csr),
	.csr_wdata_out(csr_wdata_wbu_csr),
	.csr_waddr(csr_waddr_wbu_csr),

	.mepc_out(mepc_wbu_csr),
	.mcause_out(mcause_wbu_csr),
	.mtvec_in(mtvec_csr_wbu),
	.mepc_in(mepc_csr_wbu),
	.yield_csren(yield_csren_wbu_csr),

	.valid_pre(valid_lsu_wbu),
	.ready_pre(ready_wbu_lsu),
	.ebreak_in(ebreak_lsu_wbu)
  );

  ysyx_26060166_csr csr0(
	.csr_raddr(csr_addr_iduout),
	.csr_waddr(csr_waddr_wbu_csr),
	.csr_wdata(csr_wdata_wbu_csr),
	.clk(clock),
	.csr_en(csr_en_wbu_csr),
	.rst(reset),
	.csr_rdata_out(csr_data_csr_idu),
	
	.mepc_in(mepc_wbu_csr),
	.mcause_in(mcause_wbu_csr),
	.mtvec_out(mtvec_csr_wbu),
	.mepc_out(mepc_csr_wbu),
	.yield_csren(yield_csren_wbu_csr)
  );

endmodule
