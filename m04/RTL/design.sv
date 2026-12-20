module ALU8bit(
  input [7:0] A_alu, B_alu,
  input [2:0] sel,
  output reg [7:0] y,
  output [7:0] diff_alu,
  output [7:0] sum_alu,
  output reg flag_carry, flag_overflow, flag_zero
);
  wire cout_sum,cout_diff;
  RCAdderorSub_8bit adder(A_alu,B_alu,1'b0,1'b0,sum_alu,cout_sum);
  RCAdderorSub_8bit subtractor(A_alu,B_alu,1'b1,1'b1,diff_alu,cout_diff);
  wire ovf_add = (A_alu[7] == B_alu[7]) & (sum_alu[7]  != A_alu[7]);
  wire ovf_sub = (A_alu[7] != B_alu[7]) & (diff_alu[7] != A_alu[7]);
  
  always@(*)
    begin
    y             = 8'b0;      
	flag_carry    = 1'b0;    
	flag_overflow = 1'b0;  
    flag_zero     = 1'b0;
    case(sel)
      3'b000:begin
        y = sum_alu;
        flag_carry = cout_sum;
        flag_overflow = ovf_add;   
      end
      3'b001:begin 
      	y = diff_alu;
        flag_carry = cout_diff; //its just borrow gng ik
        flag_overflow = ovf_sub;
      end
      3'b010: y = A_alu & B_alu;
      3'b011: y = A_alu | B_alu;
      3'b100: y = A_alu ^ B_alu;
      3'b101: y = ~A_alu;
  	  3'b110:begin
        y=8'bx;
        flag_carry = 1'bx;
        flag_overflow = 1'bx;
        flag_zero = 1'bx;
      end
      3'b111:begin 
        
        y=8'bx;
        flag_carry = 1'bx;
        flag_overflow = 1'bx;
        flag_zero = 1'bx;
      end
    endcase
      flag_zero = (y == 8'b0);
    end
endmodule

module RCAdderorSub_8bit(
    input  [7:0] A_rca,
    input  [7:0] B_rca,
    input        Cin_rca,
    input        control_rca,   // 0 = add, 1 = subtract
    output [7:0] Sout_rca,
    output       Cout_rca
);
    wire c1, c2, c3, c4, c5, c6, c7,wctr0;
	assign wctr0=1'b0;
    FA f1(A_rca[0], B_rca[0], control_rca, control_rca, Sout_rca[0], c1);
    FA f2(A_rca[1], B_rca[1], c1,          control_rca, Sout_rca[1], c2);
    FA f3(A_rca[2], B_rca[2], c2,          control_rca, Sout_rca[2], c3);
    FA f4(A_rca[3], B_rca[3], c3,          control_rca, Sout_rca[3], c4);
    FA f5(A_rca[4], B_rca[4], c4,          control_rca, Sout_rca[4], c5);
    FA f6(A_rca[5], B_rca[5], c5,          control_rca, Sout_rca[5], c6);
    FA f7(A_rca[6], B_rca[6], c6,          control_rca, Sout_rca[6], c7);
    FA f8(A_rca[7], B_rca[7], c7,          control_rca, Sout_rca[7], Cout_rca);
endmodule

module FA(
    input  A,
    input  B,
    input  Cin,
    input  control,
    output S,
    output Cout
);
    wire w1, w2, w3, w4;
    xor x0(w4, B, control);
    xor x1(S, A, w4, Cin);
    and a1(w1, A, w4);
    and a2(w2, w4, Cin);
    and a3(w3, Cin, A);
    or  o1(Cout, w1, w2, w3);
endmodule
