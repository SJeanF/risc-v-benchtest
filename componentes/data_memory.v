module data_memory (
  input wire clk,
  input wire [31:0] addr,
  input wire [31:0] word_wr,
  input wire [3:0] byte_en,
  output wire [31:0] read_data
);
  reg [31:0] mem [0: 1023];


  initial begin
    $readmemh("./programas/busca_binaria_data.hex", mem);
  end

  wire [31:0] addr_ajustado = (addr >= 32'h00002000) ? (addr - 32'h00002000) : addr;
  assign read_data = mem[addr_ajustado[31:2]];

  always @(posedge clk) begin
    if (byte_en[0]) mem[addr_ajustado[31:2]][7:0] <= word_wr[7:0];
    if (byte_en[1]) mem[addr_ajustado[31:2]][15:8] <= word_wr[15:8];
    if (byte_en[2]) mem[addr_ajustado[31:2]][23:16] <= word_wr[23:16];
    if (byte_en[3]) mem[addr_ajustado[31:2]][31:24] <= word_wr[31:24];
  end
endmodule