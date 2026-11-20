module program_counter(
  input wire clk, 
  input wire rst,
  input wire [31:0] new_pc, 
  output reg [31:0] pc
);

  initial begin
    pc = 32'b0;
  end
  
  always @(posedge clk or posedge rst) begin 
    if (rst)
        pc <= 32'b0;
      else
        pc <= new_pc;
    end
endmodule
