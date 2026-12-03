module ysyx_26060166_bridge(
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

  assign io_master_awValid_o = 1;
  assign io_master_awaddr_o = 1;
  assign io_master_awid_o = 1;
  assign io_master_awlen_o = 1;
  assign io_master_awsize_o = 1;
  assign io_master_awburst_o = 1;
  assign io_master_wValid_o = 1;
  assign io_master_wdata_o = 1;
  assign io_master_wstrb_o = 1;
  assign io_master_wlast_o = 1;
  assign io_master_bReady_o = 1;
  assign io_master_arValid_o = 1;
  assign io_master_araddr_o = 1;
  assign io_master_arid_o = 1;
  assign io_master_arlen_o = 1;
  assign io_master_arsize_o = 1;
  assign io_master_arburst_o = 1;
  assign io_master_rReady_o = 1;
`endif

endmodule
