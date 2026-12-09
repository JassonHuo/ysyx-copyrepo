`ifdef VERILATOR
  import "DPI-C" function int vm_read(input int addr);
  import "DPI-C" function void vm_write(input int addr, input int data, input int mask);
`endif
module vga_top_apb(
  input         clock,
  input         reset,
  input  [31:0] in_paddr,
  input         in_psel,
  input         in_penable,
  input  [2:0]  in_pprot,
  input         in_pwrite,
  input  [31:0] in_pwdata,
  input  [3:0]  in_pstrb,
  output        in_pready,
  output [31:0] in_prdata,
  output        in_pslverr,

  output [7:0]  vga_r,
  output [7:0]  vga_g,
  output [7:0]  vga_b,
  output        vga_hsync,
  output        vga_vsync,
  output        vga_valid
);

  localparam h_front = 96, v_front = 2;

  localparam NONE = 0, ACCESS = 1;
  reg state;
  reg [31: 0] addr, wdata, rdata;
  assign in_prdata = rdata;

  always@(posedge clock)begin
	if(reset)begin
	  state <= NONE;
	end
	else begin
	  case(state)
		NONE:begin
		  if(in_psel)
			state <= ACCESS;
		  else
			state <= NONE;
		  addr <= in_paddr & 32'h00FFFFFF;
		  if(in_pwrite)
			wdata <= in_pwdata;
		end
		ACCESS:begin
		  if(in_pwrite)
			vm_write(addr, wdata, {{8{in_pstrb[3]}}, {8{in_pstrb[2]}}, {8{in_pstrb[1]}}, {8{in_pstrb[0]}}});
		  else
			rdata <= vm_read(addr);
		  if(in_penable)
			state <= NONE;
		end
	  endcase
	end
  end
  assign in_pready = state;

  localparam x_full = 96 + 48 + 640 + 16;
  localparam y_full = 2 + 33 + 480 + 10;

  reg [9: 0] x_cnt, y_cnt;
  always@(posedge clock)begin
	if(reset)begin
	  x_cnt <= 0;
	end
	else begin
	  if(x_cnt == x_full - 1)
		x_cnt <= 0;
	  else
		x_cnt <= x_cnt + 1;
	end
  end

  always@(posedge clock)begin
	if(reset)begin
	  y_cnt <= 0;
	end
	else begin
	  if(y_cnt == y_full - 1 && x_cnt == x_full - 1)
		y_cnt <= 0;
	  else if(x_cnt == x_full - 1)
		y_cnt <= y_cnt + 1;
	end
  end

  wire [31: 0] data_o;
  assign data_o = vga_valid ? vm_read((({22'b0, y_cnt} - 2 - 33) * 640 + {22'b0, x_cnt} - 96 - 48) << 2): 0;

  assign vga_r = {8{vga_valid}} & data_o[23: 16];
  assign vga_g = {8{vga_valid}} & data_o[15: 8];
  assign vga_b = {8{vga_valid}} & data_o[7: 0];

  assign vga_hsync = (x_cnt >= h_front);
  assign vga_vsync = (y_cnt >= v_front);

  wire x_valid = x_cnt >= 96 + 48 && x_cnt < x_full - 16;
  wire y_valid = y_cnt >= 10'd2 + 10'd33 && y_cnt < y_full - 10;

  assign vga_valid = x_valid & y_valid;

endmodule
