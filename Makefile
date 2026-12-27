SRC = rtl/sync_fifo.sv tb/fifo_if.sv tb/fifo_pkg.sv tb/tb_top.sv

sim:
	verilator --binary --timing --assert -Wno-fatal --top-module tb_top $(SRC)
	./obj_dir/Vtb_top

clean:
	rm -rf obj_dir
