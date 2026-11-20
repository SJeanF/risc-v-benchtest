module instruction_mem(
  input wire [31:0] inst_addr,
  output wire [31:0] inst_word
);  
  reg [31:0] mem [0:255];

  initial begin
    $readmemh("./programas/busca_binaria.hex", mem);
  end
  
  assign inst_word = mem[inst_addr[31:2]];
endmodule
