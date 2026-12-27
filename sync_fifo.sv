// Synchronous FIFO, first-word fall-through. DEPTH must be a power of 2.
module sync_fifo #(parameter int WIDTH = 8, parameter int DEPTH = 16) (
  input  logic             clk, rst_n, wr_en, rd_en,
  input  logic [WIDTH-1:0] din,
  output logic [WIDTH-1:0] dout,
  output logic             full, empty
);
  localparam int AW = $clog2(DEPTH);
  logic [WIDTH-1:0] mem [DEPTH];
  logic [AW:0] wptr, rptr;  // extra MSB tells full from empty

  assign empty = (wptr == rptr);
  assign full  = (wptr[AW] != rptr[AW]) && (wptr[AW-1:0] == rptr[AW-1:0]);
  assign dout  = mem[rptr[AW-1:0]];

  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin
      wptr <= '0;
      rptr <= '0;
    end else begin
      if (wr_en && !full) begin
        mem[wptr[AW-1:0]] <= din;
        wptr <= wptr + 1'b1;
      end
      if (rd_en && !empty) rptr <= rptr + 1'b1;
    end

  // Assertions
  a_not_full_and_empty: assert property (@(posedge clk) disable iff (!rst_n) !(full && empty));
  a_no_overflow: assert property (@(posedge clk) disable iff (!rst_n) full && wr_en |=> $stable(wptr));
  a_no_underflow: assert property (@(posedge clk) disable iff (!rst_n) empty && rd_en |=> $stable(rptr));
endmodule
