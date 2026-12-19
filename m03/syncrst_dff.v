module d_ff_syncrst(
	input d, clk, rst,
  	output reg q
);
  always@(posedge clk)
    if(rst) begin
      q<=1'b0;
    end
  	else begin
      q<=d;
    end
endmodule