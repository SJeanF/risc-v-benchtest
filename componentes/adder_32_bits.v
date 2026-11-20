module adder_32_bits(
  input wire [31:0] a,
  input wire [31:0] b,
  output reg [31:0] sum,
  output reg c_out
);

  always @(*) begin
    {c_out, sum} = a + b;
  end
  
endmodule
