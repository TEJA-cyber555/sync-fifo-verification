interface fifo_if (input logic clk);
  logic       rst_n, wr_en, rd_en, full, empty;
  logic [7:0] din, dout;
endinterface
