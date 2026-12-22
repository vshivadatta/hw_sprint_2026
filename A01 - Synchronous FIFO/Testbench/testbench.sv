`timescale 1ns/1ps

module fifo_sync_tb;
  parameter FIFO_DEPTH = 8;
  parameter FIFO_WIDTH = 8;

  reg clk = 0;
  reg rst_n;
  reg wr_en;
  reg rd_en;
  reg cs;
  reg  [FIFO_WIDTH-1:0] din;
  wire [FIFO_WIDTH-1:0] dout;
  wire empty;
  wire full;

  integer i;

  //DUT Instantiation
  fifo_sync #(
    .FIFO_DEPTH(FIFO_DEPTH),
    .FIFO_WIDTH(FIFO_WIDTH)
  )
  dut
  (
    .clk(clk),
    .rst_n(rst_n),
    .wr_en(wr_en),
    .rd_en(rd_en),
    .cs(cs),
    .din(din),
    .dout(dout),
    .empty(empty),
    .full(full)
  );

  // Create the clock signal
  always begin #5 clk = ~clk; end

  task write_data(input [FIFO_WIDTH-1:0] d_in);
    begin
      @(posedge clk);
      #1;
      cs = 1; wr_en = 1;
      din = d_in;
      $display($time, " write_data din = %0d", din);
      $display($time, " Full = %0d, Empty = %0d", full, empty);
      $display("\t ---------------------------");

      @(posedge clk);
      #1;
      cs = 1; wr_en = 0;
    end
  endtask

  task read_data();
    begin
      @(posedge clk);
      #1;
      cs = 1; rd_en = 1;

      @(posedge clk);
      #1;
      $display($time, " read_data dout = %0d", dout);
      $display($time, " Full = %0d, Empty = %0d", full, empty);
      $display("\t ---------------------------");

      cs = 1; rd_en = 0;
    end
  endtask

  // Create stimulus
  initial begin
    #1;
    rst_n = 0; rd_en = 0; wr_en = 0; cs = 0; din = 0;

    @(posedge clk);
    #1;
    rst_n = 1;

    $display($time, "\n SCENARIO 1");
    write_data(1);
    write_data(10);
    write_data(55);
    read_data();
    read_data();
    read_data();
    read_data();

    $display($time, "\n SCENARIO 2");
    for (i = 0; i < FIFO_DEPTH; i = i + 1) begin
      write_data(2**i);
      read_data();
    end

    $display($time, "\n SCENARIO 3");
    for (i = 0; i <= FIFO_DEPTH; i = i + 1) begin
      write_data(2**i);
    end

    for (i = 0; i < FIFO_DEPTH; i = i + 1) begin
      read_data();
    end

    #40 $finish;
  end

  initial begin
    $dumpfile("dump.vcd"); $dumpvars;
  end
endmodule