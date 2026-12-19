module mux4to1(
	input i0,i1,i2,i3,
  	input [1:0] sel,
  	output reg y
);
  always@(*)
    case(sel)
      2'b00: y = i0;
      2'b01: y = i1;
      2'b10: y = i2; 
      2'b11: y = i3;
      default: y = 1'bx;
    endcase
endmodule