// define this macro to enable fast behavior simulation
// for flash by skipping SPI transfers
//`define FAST_FLASH

module spi_top_apb #(
  parameter flash_addr_start = 32'h30000000,
  parameter flash_addr_end   = 32'h3fffffff,
  parameter spi_ss_num       = 8
) (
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
  output reg [31:0] in_prdata,
  output        in_pslverr,

  output                  spi_sck,
  output [spi_ss_num-1:0] spi_ss,
  output                  spi_mosi,
  input                   spi_miso,
  output                  spi_irq_out
);

`ifdef FAST_FLASH

wire [31:0] data;
parameter invalid_cmd = 8'h0;
flash_cmd flash_cmd_i(
  .clock(clock),
  .valid(in_psel && !in_penable),
  .cmd(in_pwrite ? invalid_cmd : 8'h03),
  .addr({8'b0, in_paddr[23:2], 2'b0}),
  .data(data)
);
assign spi_sck    = 1'b0;
assign spi_ss     = 8'b0;
assign spi_mosi   = 1'b1;
assign spi_irq_out= 1'b0;
assign in_pslverr = 1'b0;
assign in_pready  = in_penable && in_psel && !in_pwrite;
assign in_prdata  = data[31:0];

`else

  reg [4: 0] xip_in_paddr;
  reg [31: 0] xip_in_pwdata;
  reg [3: 0] xip_in_pstrb;
  reg xip_in_pwrite;
  reg xip_in_psel;
  reg xip_in_penable;
  wire [31: 0] xip_in_prdata;
  wire xip_in_pready;
  wire in_flash;
  assign in_flash = in_paddr[31: 28] == 4'h3;

  parameter NONE = 0, SET_TX = 1;
  parameter SET_DIV = 2, SET_SS = 3, SET_CTRL = 4;
  parameter WAIT_DONE = 5, READ_RX = 6;
  reg [2: 0] state, next_state;

  assign in_pready = (in_flash & state == READ_RX & xip_in_pready) || (!in_flash & xip_in_pready);

  always@(*)begin
	if(reset)
	  next_state = NONE;
	else begin
	  case(state)
		NONE: next_state = (in_flash & in_penable) ? SET_TX: NONE;
		SET_TX: next_state = xip_in_pready ? SET_DIV: SET_TX;
		SET_DIV: next_state = xip_in_pready ? SET_SS: SET_DIV;
		SET_SS: next_state = xip_in_pready ? SET_CTRL: SET_SS;
		SET_CTRL: next_state = xip_in_pready ? WAIT_DONE: SET_CTRL;
		WAIT_DONE: next_state = (~xip_in_prdata[8]) ? READ_RX: WAIT_DONE;
		READ_RX: next_state = xip_in_pready ? NONE: READ_RX;
		default: next_state = NONE;
	  endcase
	end
  end

  always@(*)begin
	xip_in_paddr = in_paddr[4: 0];
	xip_in_pwdata = in_pwdata;
	xip_in_pstrb = in_pstrb;
	xip_in_pwrite = in_pwrite;
	xip_in_psel = in_psel;
	xip_in_penable = !in_flash & in_penable;
	in_prdata = xip_in_prdata;
	case(state)
	  NONE: begin
	  end
	  SET_TX: begin
//		xip_in_paddr = {3'h`SPI_TX_0, 2'b0};
		xip_in_paddr = 5'h4;
		xip_in_pwdata = {8'h03, in_paddr[23: 0] & ~24'h3};
//		xip_in_pwdata = {in_paddr[7: 0], in_paddr[15: 8], in_paddr[23: 16], 8'h03};
//		xip_in_pwdata = {8'h01, 8'h02, 8'h03, 8'h04};
		xip_in_pstrb = 4'b1111;
		xip_in_pwrite = 1'b1;
		xip_in_psel = 1'b1;
		xip_in_penable = 1'b1;
	  end
	  SET_DIV: begin
//		xip_in_paddr = {3'h`SPI_DEVIDE, 2'b0};
		xip_in_paddr = 5'h14;
		xip_in_pwdata = 32'b1;
		xip_in_pstrb = 4'b1111;
		xip_in_pwrite = 1'b1;
		xip_in_psel = 1'b1;
		xip_in_penable = 1'b1;
	  end
	  SET_SS: begin
//		xip_in_paddr = {3'h`SPI_SS, 2'b0};
		xip_in_paddr = 5'h18;
		xip_in_pwdata = 32'b1;
		xip_in_pstrb = 4'b1111;
		xip_in_pwrite = 1'b1;
		xip_in_psel = 1'b1;
		xip_in_penable = 1'b1;
	  end
	  SET_CTRL: begin
//		xip_in_paddr = {3'h`SPI_CTRL, 2'b0};
		xip_in_paddr = 5'h10;
//		xip_in_pwdata = 32'b10010001000000;
		xip_in_pwdata = 32'b0;
		xip_in_pwdata[6: 0] = 7'd64;	//char len
		xip_in_pwdata[7] = 0;			//reserved
		xip_in_pwdata[8] = 1'b1;		//go bsy
		xip_in_pwdata[9] = 0;			//rx neg
		xip_in_pwdata[10] = 1;			//tx neg
		xip_in_pwdata[11] = 0;			//lsb
		xip_in_pwdata[12] = 1;			//ie
		xip_in_pwdata[13] = 1;			//ass
		xip_in_pstrb = 4'b1111;
		xip_in_pwrite = 1'b1;
		xip_in_psel = 1'b1;
		xip_in_penable = 1'b1;
	  end
	  WAIT_DONE: begin
		xip_in_paddr = 5'h10;
		xip_in_pwrite = 1'b0;
		xip_in_psel = 1'b1;
		xip_in_penable = 1'b1;
	  end
	  READ_RX: begin
		integer i;
//		xip_in_paddr = {3'h`SPI_RX_1, 2'b0};
		xip_in_paddr = 5'h0;
		xip_in_pstrb = 4'b1111;
		xip_in_penable = 1'b1;
		for(i = 0; i < 4; i = i + 1)begin
		  in_prdata[i * 8 +: 8] = xip_in_prdata[(3 - i) * 8 +: 8];
		end
	  end
	  default: begin
		xip_in_paddr = in_paddr[4: 0];
		xip_in_pwdata = in_pwdata;
		xip_in_pstrb = in_pstrb;
		xip_in_pwrite = in_pwrite;
		xip_in_psel = in_psel;
		xip_in_penable = in_penable;
		in_prdata = xip_in_prdata;
	  end
	endcase
  end

  always@(posedge clock)begin
	/*
	if(|state)
	  $display(state);
	*/
	if(reset)
	  state <= NONE;
	else
	  state <= next_state;
  end

spi_top u0_spi_top (
  .wb_clk_i(clock),
  .wb_rst_i(reset),
  .wb_adr_i(xip_in_paddr[4:0]),
  .wb_dat_i(xip_in_pwdata),
  .wb_dat_o(xip_in_prdata),
  .wb_sel_i(xip_in_pstrb),
  .wb_we_i (xip_in_pwrite),
  .wb_stb_i(xip_in_psel),
  .wb_cyc_i(xip_in_penable),
  .wb_ack_o(xip_in_pready),
  .wb_err_o(in_pslverr),
  .wb_int_o(spi_irq_out),

  .ss_pad_o(spi_ss),
  .sclk_pad_o(spi_sck),
  .mosi_pad_o(spi_mosi),
  .miso_pad_i(spi_miso)
);

/*
spi_top u0_spi_top (
  .wb_clk_i(clock),
  .wb_rst_i(reset),
  .wb_adr_i(in_paddr[4:0]),
  .wb_dat_i(in_pwdata),
  .wb_dat_o(in_prdata),
  .wb_sel_i(in_pstrb),
  .wb_we_i (in_pwrite),
  .wb_stb_i(in_psel),
  .wb_cyc_i(in_penable),
  .wb_ack_o(in_pready),
  .wb_err_o(in_pslverr),
  .wb_int_o(spi_irq_out),

  .ss_pad_o(spi_ss),
  .sclk_pad_o(spi_sck),
  .mosi_pad_o(spi_mosi),
  .miso_pad_i(spi_miso)
);
*/

`endif // FAST_FLASH

endmodule
