module rippleCarryAdder_4bit(
    input [3:0] A_rca,
    input [3:0] B_rca,
    input Cin_rca,
    output [3:0] Sout_rca,
    output Cout_rca
    );
    wire c1,c2,c3;
    FA f1(A_rca[0], B_rca[0], Cin_rca, Sout_rca[0], c1);
    FA f2(A_rca[1], B_rca[1], c1, Sout_rca[1], c2);
    FA f3(A_rca[2], B_rca[2], c2, Sout_rca[2], c3);
    FA f4(A_rca[3], B_rca[3], c3, Sout_rca[3], Cout_rca);
endmodule

  module FA(
    input A,
    input B,
    input Cin,
    output S,
    output Cout
    );
    wire w1;
    wire w2;
    wire w3;
    
    xor x1(S,A,B,Cin);
    and a1(w1,A,B);
    and a2(w2,B,Cin);
    and a3(w3,Cin,A);
    or o1(Cout,w1,w2,w3);
endmodule00:57 20-12-2026