module d_ff_asyncrst(
	input d, clk, rst,
  	output reg q
);
  always@(posedge clk or posedge rst)
    if(rst) begin
      q<=1'b0;
    end
  	else begin
      q<=d;
    end
endmodule