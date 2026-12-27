package fifo_pkg;

  class transaction;
    rand bit       wr_en, rd_en;
    rand bit [7:0] din;
    bit [7:0]      dout;
    bit            full, empty;
  endclass

  // Drives random traffic. Phases bias writes or reads so the FIFO fills and drains.
  class driver;
    virtual fifo_if vif;
    function new(virtual fifo_if vif); this.vif = vif; endfunction

    task run(int cycles);
      transaction t = new();
      for (int i = 0; i < cycles; i++) begin
        int wr_pct = ((i / 100) % 2 == 0) ? 80 : 20;
        if (!t.randomize()) $fatal(1, "randomize failed");
        @(negedge vif.clk);
        vif.wr_en = ($urandom_range(99) < wr_pct);
        vif.rd_en = ($urandom_range(99) < 100 - wr_pct);
        vif.din   = t.din;
      end
      @(negedge vif.clk);
      vif.wr_en = 0;
      vif.rd_en = 0;
    endtask
  endclass

  // Samples just before each rising edge, when signals are stable.
  class monitor;
    virtual fifo_if vif;
    mailbox #(transaction) mbx;
    function new(virtual fifo_if vif, mailbox #(transaction) mbx);
      this.vif = vif;
      this.mbx = mbx;
    endfunction

    task run();
      forever begin
        @(negedge vif.clk);
        #4;
        if (vif.rst_n) begin
          transaction t = new();
          t.wr_en = vif.wr_en; t.rd_en = vif.rd_en;
          t.din   = vif.din;   t.dout  = vif.dout;
          t.full  = vif.full;  t.empty = vif.empty;
          mbx.put(t);
        end
      end
    endtask
  endclass

  // Compares the DUT against a queue-based reference model and counts coverage.
  class scoreboard;
    mailbox #(transaction) mbx;
    bit [7:0] model[$];
    int checks, errors;
    int cov_full, cov_empty, cov_wr_when_full, cov_rd_when_empty, cov_rd_wr;

    function new(mailbox #(transaction) mbx); this.mbx = mbx; endfunction

    function void check(bit ok, string msg);
      checks++;
      if (!ok) begin
        errors++;
        $display("[%0t] ERROR: %s", $time, msg);
      end
    endfunction

    task run();
      transaction t;
      forever begin
        bit was_full, was_empty;
        mbx.get(t);
        was_full  = (model.size() == 16);
        was_empty = (model.size() == 0);
        check(t.full == was_full, "full flag mismatch");
        check(t.empty == was_empty, "empty flag mismatch");
        if (!was_empty) check(t.dout == model[0], "data mismatch");

        if (was_full) cov_full++;
        if (was_empty) cov_empty++;
        if (was_full && t.wr_en) cov_wr_when_full++;
        if (was_empty && t.rd_en) cov_rd_when_empty++;
        if (t.wr_en && t.rd_en) cov_rd_wr++;

        if (t.rd_en && !was_empty) void'(model.pop_front());
        if (t.wr_en && !was_full) model.push_back(t.din);
      end
    endtask

    function void report();
      bit covered = cov_full > 0 && cov_empty > 0 && cov_wr_when_full > 0 &&
                    cov_rd_when_empty > 0 && cov_rd_wr > 0;
      $display("Checks: %0d  Errors: %0d", checks, errors);
      $display("Coverage hits: full=%0d empty=%0d wr_full=%0d rd_empty=%0d rd_wr=%0d",
               cov_full, cov_empty, cov_wr_when_full, cov_rd_when_empty, cov_rd_wr);
      $display("RESULT: %s", (errors == 0 && checks > 0 && covered) ? "PASS" : "FAIL");
    endfunction
  endclass

endpackage
