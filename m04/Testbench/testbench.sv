`timescale 1ns/1ps

module ALU8bit_tb;

  reg  [7:0] A_alu, B_alu;
  reg  [2:0] sel;
  wire [7:0] y;
  wire [7:0] diff_alu;
  wire [7:0] sum_alu;
  wire       flag_carry, flag_overflow, flag_zero;

  integer i;

  ALU8bit dut (
    .A_alu(A_alu),
    .B_alu(B_alu),
    .sel(sel),
    .y(y),
    .diff_alu(diff_alu),
    .sum_alu(sum_alu),
    .flag_carry(flag_carry),
    .flag_overflow(flag_overflow),
    .flag_zero(flag_zero)
  );

  task apply;
    input [7:0] a;
    input [7:0] b;
    input [2:0] s;
    begin
      A_alu = a;
      B_alu = b;
      sel   = s;
      #10;
    end
  endtask

  initial begin
    $dumpfile("ALU8bit_tb.vcd");
    $dumpvars(0, ALU8bit_tb);

    A_alu = 8'h00;
    B_alu = 8'h00;
    sel   = 3'b000;
    #10;

    apply(8'd10,  8'd20,  3'b000);
    apply(8'd100, 8'd50,  3'b000);
    apply(8'hFF,  8'h01,  3'b000);
    apply(8'h80,  8'h80,  3'b000);
    apply(8'd0,   8'd0,   3'b000);

    apply(8'd30,  8'd10,  3'b001);
    apply(8'd10,  8'd30,  3'b001);
    apply(8'd50,  8'd50,  3'b001);
    apply(8'd100, 8'h9C,  3'b001);
    apply(8'h80,  8'h01,  3'b001);

    apply(8'hF0,  8'h3C,  3'b010);
    apply(8'hF0,  8'h0F,  3'b010);

    apply(8'hF0,  8'h0F,  3'b011);
    apply(8'h00,  8'h00,  3'b011);

    apply(8'hAA,  8'h55,  3'b100);
    apply(8'hFF,  8'hFF,  3'b100);

    apply(8'hAA,  8'h00,  3'b101);
    apply(8'hFF,  8'h00,  3'b101);

    apply(8'h12,  8'h34,  3'b110);
    apply(8'h12,  8'h34,  3'b111);

    for (i = 0; i < 40; i = i + 1) begin
      apply($random, $random, i % 8);
    end

    #10;
    $finish;
  end

endmodule