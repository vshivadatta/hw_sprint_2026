module fifo_sync
  #(
    parameter FIFO_DEPTH = 8,
    parameter FIFO_WIDTH = 8
  )
  //ports section
  (
  	input clk,
    input rst_n,
    input wr_en,
    input rd_en,
    input cs,
    input [FIFO_WIDTH-1:0] din,
    output reg [FIFO_WIDTH-1:0] dout,
    output full,
    output empty
  );
  
  localparam FIFO_DEPTH_LOG = $clog2(FIFO_DEPTH);
  reg [FIFO_WIDTH-1:0] fifo [0:FIFO_DEPTH-1];
  reg [FIFO_DEPTH_LOG:0] wr_ptr;
  reg [FIFO_DEPTH_LOG:0] rd_ptr;
  assign empty = (rd_ptr == wr_ptr);
  assign full = (rd_ptr == {~wr_ptr[FIFO_DEPTH_LOG],wr_ptr[FIFO_DEPTH_LOG-1:0]});
  always@(posedge clk or negedge rst_n) 
    begin
      if(!rst_n)
        begin
          wr_ptr<=0;
          rd_ptr<=0;
          dout<=0;
        end
      else begin
        if(cs && wr_en && !full)
          begin
            fifo [wr_ptr[FIFO_DEPTH_LOG-1:0]]<=din;
            wr_ptr <= wr_ptr+1'b1;
          end
        if(cs && rd_en && !empty)
          begin
            dout <= fifo [rd_ptr[FIFO_DEPTH_LOG-1:0]];
            rd_ptr <= rd_ptr + 1'b1;
          end
      end
    end
endmodule     

