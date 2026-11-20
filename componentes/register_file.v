module register_file(
  input wire clk,
  input wire [4:0] a_1,
  input wire [4:0] a_2,
  input wire [4:0] a_3,
  input wire wr_en,
  input wire [31:0] w_wr,
  output wire [31:0] w_1,
  output wire [31:0] w_2
);  
  integer i;
  reg [31:0] regs [31:0];
  
  initial begin
    for (i = 0; i < 32; i = i + 1) regs[i] = 0;
    regs[2] = 32'd1023;  // colocando o sp para o ultimo endereço da memoria de dados
  end
  
  assign w_1 = regs[a_1];
  assign w_2 = regs[a_2];

  always @(posedge clk) begin
    if (wr_en & a_3 != 5'b0) begin
      regs[a_3] = w_wr;
    end
  end
endmodule
