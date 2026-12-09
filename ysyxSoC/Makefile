V_FILE_GEN   = build/ysyxSoCTop.sv
V_FILE_FINAL = build/ysyxSoCFull.v
SCALA_FILES = $(shell find src/ -name "*.scala")

# Firtool version
FIRTOOL_VERSION = 1.105.0
FIRTOOL_PATCH_DIR = $(shell pwd)/patch/firtool

$(V_FILE_FINAL): $(SCALA_FILES)
# Replace firtool with a newer version
# TODO: This can be removed after chisel publishes a new version
	@./patch/update-firtool.sh $(FIRTOOL_VERSION) $(FIRTOOL_PATCH_DIR)
	CHISEL_FIRTOOL_PATH=$(FIRTOOL_PATCH_DIR)/firtool-$(FIRTOOL_VERSION)/bin \
	mill -i ysyxsoc.runMain ysyx.Elaborate --target-dir $(@D)
	mv $(V_FILE_GEN) $@
	sed -i -e 's/_\(aw\|ar\|w\|r\|b\)_\(\|bits_\)/_\1/g' $@
	sed -i '/firrtl_black_box_resource_files.f/, $$d' $@
	sed -i -E "/wire *\[[0-9]+:[0-9]+\] *_asic_sdram_dqm/s/1/3/" $@
	sed -E -i "/wire *\[[0-9]+ *: *[0-9]\] *_dq_wire/s/15/31/" $@
	sed -E -i "/inout * \[[0-9]+ *: *[0-9]+\] *sdram_d/s/15/31/" $@
	sed -i -E "/sdram_dqm,/s/sdram_dqm,/  output \[3: 0\] sdram_dqm,/" $@
	sed -E -i "/sdram_bundle_dqm,/s/sdram_bundle_dqm,/  output [3: 0] sdram_bundle_dqm,/" $@
	sed -E -i "/inout * \[[0-9]+ *: *[0-9]+\] *sdram_bundle_dq/s/15/31/" $@
	sed -i -E "/wire *_asic_sdram_cs;/s/wire */wire [1:0]  /" $@
	sed -E -i "/sdram_cs,/s/sdram_cs/output [1:0] sdram_cs/" $@
	sed -i -E "/sdram_bundle_cs,/s/sdram_bundle_cs/output [1:0] sdram_bundle_cs/" $@
	sed -E -i "/sdram_bundle_ras,/s/sdram_bundle_ras/output  sdram_bundle_ras/" $@
	sed -i -E "/sdram_ras,/s/sdram_ras/output sdram_ras/" $@
	sed -i "s/ysyx_00000000/ysyx_26060166/" $@

verilog: $(V_FILE_FINAL)

clean:
	-rm -rf build/

dev-init:
	git submodule update --init --recursive
	cd rocket-chip && git apply ../patch/rocket-chip.patch

.PHONY: verilog clean dev-init
