`ifdef VERILATOR
  import "DPI-C" function int sdram_read(input int addr, input int chip_no);
  import "DPI-C" function void sdram_write(input int addr, input int data, input int mask, input int chip_no);
`endif
module sdram(
  input        clk,
  input        cke,
  input [1: 0] cs,
  input        ras,
  input        cas,
  input        we,
  input [12:0] a,
  input [ 1:0] ba,
  input [ 3:0] dqm,
  inout [31: 0] dq
);

  sdram_chip #(0) chip_0(
  .clk(clk),
  .cke(cke),
  .cs(cs[0]),
  .ras(ras),
  .cas(cas),
  .we(we),
  .a(a),
  .ba(ba),
  .dqm(dqm[1: 0]),
  .dq(dq[15: 0])
  );

  sdram_chip #(1) chip_1(
  .clk(clk),
  .cke(cke),
  .cs(cs[0]),
  .ras(ras),
  .cas(cas),
  .we(we),
  .a(a),
  .ba(ba),
  .dqm(dqm[3: 2]),
  .dq(dq[31: 16])
  );

  sdram_chip #(2) chip_2(
  .clk(clk),
  .cke(cke),
  .cs(cs[1]),
  .ras(ras),
  .cas(cas),
  .we(we),
  .a(a),
  .ba(ba),
  .dqm(dqm[1: 0]),
  .dq(dq[15: 0])
  );

  sdram_chip #(3) chip_3(
  .clk(clk),
  .cke(cke),
  .cs(cs[1]),
  .ras(ras),
  .cas(cas),
  .we(we),
  .a(a),
  .ba(ba),
  .dqm(dqm[3: 2]),
  .dq(dq[31: 16])
  );

endmodule

module sdram_chip #(
  parameter CHIP_NO = 0
)
(
  input        clk,
  input        cke,
  input        cs,
  input        ras,
  input        cas,
  input        we,
  input [12:0] a,
  input [ 1:0] ba,
  input [ 1:0] dqm,
  inout [15:0] dq
);
  
  reg [12: 0] row_addr [0: 3];
  reg [1: 0] bank_addr;
  reg [9: 0] col_addr;
  reg [12: 0] mode;
  reg [31: 0] burst_addr;

  wire [2: 0] cas_latency;
  wire [3: 0] burst_len;
  reg [2: 0] late_counter;
  reg [3: 0] burst_counter;

  assign cas_latency = mode[6: 4];
  assign burst_len = (mode[2: 0] == 0) ? 4'h1: 
	(mode[2: 0] == 1 ? 4'h2: 
	(mode[2: 0] == 2 ? 4'h4:4'h8)
	);

  wire [2: 0] cmd;
  assign cmd = {ras, cas, we};
  localparam NOP = 3'b111, ACTIVE = 3'b011, READ = 3'b101, WRITE = 3'b100,
	BURST_TERM = 3'b110, PRECHARGE = 3'b010, AUTO_FRESH = 3'b001, LOAD_MODE = 3'b000;

  reg read, write;
  always@(posedge clk)begin
	if(cke & ~cs)begin
	  case(cmd)
		NOP: begin
		end
		ACTIVE: begin
		  row_addr[ba] <= a;
		  bank_addr <= ba;
		end
		READ: begin
		  col_addr <= a[9: 0];
		  bank_addr <= ba;
		end
		WRITE: begin
		  col_addr <= a[9: 0];
		  bank_addr <= ba;
		end
		BURST_TERM: begin
		end
		PRECHARGE: begin
		end
		AUTO_FRESH: begin
		end
		LOAD_MODE: begin
		  mode <= a;
		end
	  endcase
	end
  end

  localparam NONE = 0, LATENCY = 1, BURST_OUT = 2, BURST_IN = 3;
  reg [2: 0] state, next_state;

  always@(*)begin
	if(cke & cs)
	  next_state = NONE;
	else begin
	  case(state)
		NONE: next_state = (cmd == READ ) ? LATENCY: (cmd == WRITE ? (burst_len == 1 ? NONE: BURST_IN): NONE);
		LATENCY: next_state = (late_counter == 0) ? (read ? BURST_OUT: BURST_IN): LATENCY;
		BURST_IN: next_state = (cmd == BURST_TERM | burst_counter == burst_len - 1) ? NONE: BURST_IN;
		BURST_OUT: next_state = (cmd == BURST_TERM | burst_counter == burst_len - 1) ? NONE: BURST_OUT;
		default: next_state = NONE;
	  endcase
	end
  end

  always@(posedge clk)begin
	if(cke & ~cs)
	  state <= next_state;
	else
	  state <= NONE;
  end

  always@(posedge clk)begin
	case(state)
	  NONE:begin
		if(cmd == READ)
		  read <= 1'b1;
		else if(cmd == WRITE)
		  write <= 1'b1;
	  end
	  BURST_IN:
		write <= 1'b0;
	  BURST_OUT:
		read <= 1'b0;
	endcase
  end

  always@(negedge clk)begin
	case(state)
	  NONE: late_counter <= cas_latency - 1;
	  LATENCY: late_counter <= late_counter - 1;
	endcase
  end

  always@(posedge clk or negedge cke)begin
	if(~cke)
	  burst_counter <= 0;
	else if(cke & ~cs)begin
	  if(state == NONE)begin
		if(cmd == WRITE) burst_counter <= 1;
		else burst_counter <= 0;
	  end
	  else if(state == BURST_IN || state == BURST_OUT)
		burst_counter <= burst_counter + 1;
	end
	/*
	else if((state == BURST_IN || state == BURST_OUT)
	  burst_counter <= burst_counter + 1;
	*/
	/*
	else if(state == NONE || state == LATENCY)
	  burst_counter <= 0;
	*/
  end

  localparam Sequential = 0, Interleaved = 1;
  always@(*)begin
	case(state)
	  NONE: burst_addr = ba * 8192 * 512 + (row_addr[ba] * 512 + {22'b0, (cmd == WRITE ? a[9: 0]: col_addr)});
	  BURST_IN, BURST_OUT: burst_addr = bank_addr * 8192 * 512 + (row_addr[bank_addr] * 512 + {22'b0, col_addr} + {28'b0, burst_counter});
	 /*
	  NONE: burst_addr = {8'b0, ba, row_addr,cmd == WRITE ? a[8: 0]: col_addr[8: 0]};
	  BURST_IN: burst_addr = {8'b0, ba, row_addr,col_addr[8: 0]} + {28'b0, burst_counter};
	  default: burst_addr = {8'b0, ba, row_addr,col_addr[8: 0]};
	  */
	endcase
  end

  always@(posedge clk)begin
	if(cke & ~cs)begin
	  if(state == BURST_IN)
		sdram_write(burst_addr, {16'b0, dq}, {30'b0, dqm}, CHIP_NO);
	  else if(state == NONE && cmd == WRITE)
		sdram_write(burst_addr, {16'b0, dq}, {30'b0, dqm}, CHIP_NO);
	end
	/*
	if(state == BURST_IN)
	  $display("addr: %08x, data: %08x", burst_addr, dq);
	*/
  end

  assign dq = (state == BURST_OUT) ? sdram_read(burst_addr, CHIP_NO)[15: 0]: 16'bz;

endmodule
