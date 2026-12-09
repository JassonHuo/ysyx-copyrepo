`ifdef VERILATOR
  import "DPI-C" function int psram_read(input int addr);
  import "DPI-C" function void psram_write(input int addr, input int data);
`endif
module psram(
  input sck,
  input ce_n,
  inout [3:0] dio
);

//  assign dio = 4'bz;
  reg [7: 0] cmd;
  reg [23: 0] addr;
  reg [31: 0] data;
  reg [31: 0] data_out;
  reg [5: 0] bit_cnt;

  reg [7: 0] byte1;
  reg [7: 0] byte2;
  reg [7: 0] byte3;
  reg [7: 0] byte4;

  reg qpi_mode;

  /*
  parameter CMD_IN = 0, ADDR_IN = 1, READ_DELAY = 2, DATA_OUT = 3, DATA_WRITE = 4, DATA_IN = 5;
  reg [2: 0] state, next_state;

  always@(*)begin
	if(ce_n)
	  next_state = CMD_IN;
	else begin
	  case(state)
		CMD_IN: next_state = (bit_cnt == 8) ? ADDR_IN: CMD_IN;
		ADDR_IN: next_state = (bit_cnt == 14) ? (cmd == 8'hEB ? READ_DELAY: DATA_IN): ADDR_IN;
		READ_DELAY: next_state = (bit_cnt == 20) ? DATA_OUT: READ_DELAY;
		DATA_OUT: next_state = (bit_cnt == 28) ? CMD_IN: DATA_OUT;
		DATA_IN: next_state = (bit_cnt == 
		default: next_state = CMD_IN;
	  endcase
	end
  end

  always@(posedge sck)begin
	if(ce_n)
	  state <= CMD_IN;
	else
	  state <= next_state;
  end
  */
  parameter CMD_IN = 0, ADDR_IN = 1, READ_DUMMY = 2, DATA_OUT = 3;
  parameter IN_BYTE1 = 4, IN_BYTE2 = 5, IN_BYTE3 = 6, IN_BYTE4 = 7, DONE = 8;
  reg [3: 0] state, next_state;

  always@(*)begin
	if(ce_n)
	  next_state = CMD_IN;
	else begin
	  case(state)
		CMD_IN: next_state = (bit_cnt == 7) ? (cmd == 8'h35 ? DONE: ADDR_IN): CMD_IN;
		ADDR_IN: next_state = (bit_cnt == 13) ? (cmd == 8'hEB ? READ_DUMMY: IN_BYTE1): (bit_cnt == 8 && cmd == 8'h35 ? DONE: ADDR_IN);
		READ_DUMMY: next_state = (bit_cnt == 20) ? DATA_OUT: READ_DUMMY;
		DATA_OUT: next_state = (bit_cnt == 28) ? CMD_IN: DATA_OUT;
		IN_BYTE1: next_state = (bit_cnt == 15) ? IN_BYTE2: IN_BYTE1;
		IN_BYTE2: next_state = (bit_cnt == 17) ? IN_BYTE3: IN_BYTE2;
		IN_BYTE3: next_state = (bit_cnt == 19) ? IN_BYTE4: IN_BYTE3;
		IN_BYTE4: next_state = (bit_cnt == 21) ? DONE: IN_BYTE4;
		DONE: next_state = DONE;
		default: next_state = CMD_IN;
	  endcase
	end
  end

  always@(posedge sck or posedge ce_n)begin
	if(ce_n)
	  state <= CMD_IN;
	else
	  state <= next_state;
  end

  wire qpi_mode_next = qpi_mode | (state == DONE && cmd == 8'h35);
  always@(posedge sck or posedge ce_n)begin
	if(state == DONE && cmd == 8'h35)
	  qpi_mode <= 1'b1;
	if(ce_n)
	  bit_cnt <= qpi_mode_next ? 6'h6: 6'b0;
	else
	  bit_cnt <= bit_cnt + 1;
  end

  always@(posedge sck or posedge ce_n)begin
	if(ce_n)begin
	  cmd <= 8'b0;
	  addr <= 24'b0;
//	  data <= 32'b0;
	  byte1 <= 8'b0;
	  byte2 <= 8'b0;
	  byte3 <= 8'b0;
	  byte4 <= 8'b0;
	end
	else begin
	  case(state)
		CMD_IN: cmd <= (qpi_mode ? {cmd[3: 0], dio}: {cmd[6: 0], dio[0]});
		ADDR_IN: addr <= {addr[19: 0], dio};
		READ_DUMMY: data <= psram_read({8'b0, addr});
//		DATA_OUT: data <= {data[27: 0], 4'b0};
		IN_BYTE1: begin
		  byte1 <= {byte1[3: 0], dio};
		end
		IN_BYTE2: begin
		  byte2 <= {byte2[3: 0], dio};
		end
		IN_BYTE3: begin
		  byte3 <= {byte3[3: 0], dio};
		end
		IN_BYTE4: begin
		  byte4 <= {byte4[3: 0], dio};
		end
	  endcase
	end
  end

  always@(negedge sck)begin
	integer i;
	/*
	for(i = 0; i < 4; i = i + 1)
	  data_out[i * 8 +: 8] = data[(3 - i) * 8 +: 8];
	*/
//	data_out <= data;
	case(state)
	  IN_BYTE2: if(cmd == 8'h38) psram_write({8'b0, addr}, {24'b0, byte1});
	  IN_BYTE3: if(cmd == 8'h38) psram_write({8'b0, addr} + 1, {24'b0, byte2});
	  IN_BYTE4: if(cmd == 8'h38) psram_write({8'b0, addr} + 2, {24'b0, byte3});
	  DONE: if(cmd == 8'h38) psram_write({8'b0, addr} + 3, {24'b0, byte4});
	  READ_DUMMY: 
		for(i = 0; i < 4; i = i + 1)
		  data_out[i * 8 +: 8] <= data[(3 - i) * 8 +: 8];
//	   data_out <= data;
	  DATA_OUT: data_out <= {data_out[27: 0], 4'b0};
	endcase
  end

  /*
  always@(posedge ce_n)begin
	case(state)
	  IN_BYTE1: if(next_state == state + 1) psram_write({8'b0, addr}, {24'b0, byte1});
	  IN_BYTE2: if(next_state == state + 1) psram_write({8'b0, addr}, {24'b0, byte2});
	  IN_BYTE3: if(next_state == state + 1) psram_write({8'b0, addr}, {24'b0, byte3});
	  IN_BYTE4: if(next_state == state + 1) psram_write({8'b0, addr}, {24'b0, byte4});
	endcase
  end
  */

  assign dio = (state == DATA_OUT) ? data_out[31: 28]: 4'bz;

endmodule
