module shiftreg3bit(
	input d_in, clk, rst,
  	output reg q1,q2,q3
);
  always@(posedge clk or posedge rst)
    if(rst) begin
      q1<=1'b0;
  	  q2<=1'b0;
  	  q3<=1'b0;
    end
  	else begin
       q1<=d_in;
  	   q2<=q1;
  	   q3<=q2;
    end
endmodule