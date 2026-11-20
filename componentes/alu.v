module alu (
  input wire [3:0] alu_ctrl,
  input wire [31:0] a,
  input wire [31:0] b,
  output reg [31:0] res,
  output wire zero,
  output wire a_lt_b,
  output wire a_ltu_b
);
  
  wire [4:0] shamt = b[4:0];

  always @(*) begin
    case (alu_ctrl)
      4'b0000: res = a + b;                                //add
      4'b0001: res = a - b;                                //sub
      4'b0010: res = a & b;                                //and
      4'b0011: res = a | b;                                //or
      4'b0100: res = a ^ b;                                //xor
      4'b0101: res = ($signed(a) < $signed(b))? 1: 0;      //slt
      4'b0110: res = ($unsigned(a) < $unsigned(b))? 1: 0;  //stlu   
      4'b0111: res = a << shamt;                           //sll
      4'b1000: res = a >> shamt;                           //srl
      4'b1001: res = $signed(a) >>> shamt;                 //sra
      default: res = 32'b0;
    endcase
  end
  
    assign zero = (res == 32'b0);
    assign a_lt_b = ($signed(a) < $signed(b));
    assign a_ltu_b = ($unsigned(a) < $unsigned(b));
endmodule