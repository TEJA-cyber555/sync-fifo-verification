`timescale 1ns/1ns
module tb_top;
  import fifo_pkg::*;

  logic clk = 0;
  always #5 clk = ~clk;

  fifo_if intf (clk);
  sync_fifo dut (
    .clk(clk), .rst_n(intf.rst_n), .wr_en(intf.wr_en), .rd_en(intf.rd_en),
    .din(intf.din), .dout(intf.dout), .full(intf.full), .empty(intf.empty)
  );

  initial begin
    mailbox #(transaction) mbx = new();
    driver     drv = new(intf);
    monitor    mon = new(intf, mbx);
    scoreboard scb = new(mbx);

    intf.rst_n = 0; intf.wr_en = 0; intf.rd_en = 0; intf.din = 0;
    repeat (3) @(negedge clk);
    intf.rst_n = 1;

    fork
      mon.run();
      scb.run();
    join_none
    drv.run(2000);
    repeat (2) @(negedge clk);
    scb.report();
    $finish;
  end
endmodule
