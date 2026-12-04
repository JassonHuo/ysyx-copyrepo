ifeq ($(ARCH),riscv32e-ysyxsoc)
    TOPNAME = ysyxSoCFull
    NXDC_FILE = constr/top.nxdc

else ifeq ($(ARCH),riscv32e-npc)
    TOPNAME = ysyx_26060166

endif
#NXDC_FILE = constr/top.nxdc
INC_PATH ?= 

include ../Makefile 
ifeq ($(ARCH),riscv32e-ysyxsoc)
include $(NVBOARD_HOME)/scripts/nvboard.mk
endif

VERILATOR = verilator
VERILATOR_CFLAGS += -MMD --build -cc -O3 --x-assign fast \
					--x-initial fast --noassert \
					--timescale "1ns/1ns" --no-timing \
					--autoflush
ifeq ($(ARCH),riscv32e-npc)
	VERILATOR_CFLAGS += -DCONFIG_NPC
endif

BUILD_DIR = ./build
OBJ_DIR = $(BUILD_DIR)/obj_dir
BIN = $(BUILD_DIR)/$(TOPNAME)

#include $(FILELIST_MK)
LIBCAPSTONE = $(NPC_HOME)/capstone/repo/libcapstone.so.5
LDFLAGS += -ldl
INC_PATH += $(NPC_HOME)/capstone/repo/include
LIBNEMUDIFF = $(NEMU_HOME)/build/riscv32-nemu-interpreter-so
INC_PATH += $(NEMU_HOME)/include

$(LIBCAPSTONE):
	$(MAKE) -C $(NPC_HOME)/capstone

csrc/disasm.c: $(LIBCAPSTONE)
csrc/main.cpp: $(LIBCAPSTONE)


default: $(BIN)

$(shell mkdir -p $(BUILD_DIR))

ifeq ($(ARCH),riscv32e-ysyxsoc)
SRC_AUTO_BIND = $(abspath $(BUILD_DIR)/auto_bind.cpp)
$(SRC_AUTO_BIND) : $(NXDC_FILE)
	python3 $(NVBOARD_HOME)/scripts/auto_pin_bind.py $^ $@
endif

VSRC = $(NPC_HOME)/vsrc/*.v
ifeq ($(ARCH),riscv32e-ysyxsoc)
VSRC += $(shell find $(SOC_HOME)/perip -name "*.v")
VSRC += $(SOC_HOME)/build/ysyxSoCFull.v
VERILATOR_INCPATH += $(SOC_HOME)/perip/uart16550/rtl
VERILATOR_INCPATH += $(SOC_HOME)/perip/spi/rtl
endif
CSRC = $(NPC_HOME)/csrc/*.c
CSRC += $(NPC_HOME)/csrc/*.cpp
CSRC += $(SRC_AUTO_BIND)
VERILATOR_INCPATH += $(NPC_HOME)/vsrc
VERILATOR_INCFLAGS = $(addprefix -I, $(VERILATOR_INCPATH))

INCFLAGS = $(addprefix -I, $(INC_PATH))
CXXFLAGS += $(INCFLAGS) -DTOP_NAME="\"V$(TOPNAME)\""
CXXFLAGS += -O3 -g
#CXXFLAGS += -DCONFIG_ITRACE
#CXXFLAGS += -DCONFIG_MTRACE
#CXXFLAGS += -DCONFIG_FTRACE
#CXXFLAGS += -DCONFIG_DIFFTEST
#CXXFLAGS += -DCONFIG_MEMDIFFTEST
#CXXFLAGS += -DCONFIG_WAVE

#CXXFLAGS += -fsanitize=address
#LDFLAGS += -fsanitize=address

ifneq ($(ARCH),riscv32e-ysyxsoc)
	CXXFLAGS += -DCONFIG_NPC
endif

LDFLAGS += -lreadline -g


ifeq ($(ARCH),riscv32e-ysyxsoc)
$(BIN): $(VSRC) $(CSRC) $(NVBOARD_ARCHIVE)
	@rm -rf $(OBJ_DIR)
	$(VERILATOR) $(VERILATOR_CFLAGS) \
		--top-module $(TOPNAME) $^ \
		$(addprefix -CFLAGS , $(CXXFLAGS)) $(addprefix -LDFLAGS , $(LDFLAGS)) \
		--Mdir $(OBJ_DIR) --exe -o $(abspath $(BIN))\
		-j 0 $(VERILATOR_INCFLAGS)\
		--trace-vcd
else ifeq ($(ARCH),riscv32e-npc)
$(BIN): $(VSRC) $(CSRC)
	@rm -rf $(OBJ_DIR)
	$(VERILATOR) $(VERILATOR_CFLAGS) \
		--top-module $(TOPNAME) $^ \
		$(addprefix -CFLAGS , $(CXXFLAGS)) $(addprefix -LDFLAGS , $(LDFLAGS)) \
		--Mdir $(OBJ_DIR) --exe -o $(abspath $(BIN))\
		-j 0 $(VERILATOR_INCFLAGS)\
		--trace-vcd
endif


IMG ?= $(NPC_HOME)/csrc/add.bin
ELF ?= $(NPC_HOME)/csrc/add.elf


all: default
#	@echo "Write this Makefile by your self."

run: $(BIN)
#	@$^
	$(call git_commit, "sim RTL") # DO NOT REMOVE THIS LINE!!!
	$(BIN) -f $(IMG) $(NPCFLAGS) -e $(ELF) -b

perf : $(BIN)
	$(MAKE) -C ../yosys-sta sta
	$(MAKE) -C ../am-kernels/benchmarks/microbench run \
	  ARCH=riscv32e-ysyxsoc mainargs=train

sta : 
	$(MAKE) -C ../yosys-sta sta

gdb: $(BIN)
	gdb $(BIN) -f $(IMG) $(NPCFLAGS) -e $(ELF) 

clean: 
	rm -rf $(BUILD_DIR)


sim: run 
	$(call git_commit, "sim RTL") # DO NOT REMOVE THIS LINE!!!
	#@echo "Write this Makefile by your self."

.PHONY: default all clean run perf sta
