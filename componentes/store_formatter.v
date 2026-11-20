module store_formatter (
  input wire mem_wr,            
  input wire [1:0] mem_size,    
  input wire [1:0] addr_lsb,   
  input wire [31:0] raw_data,   
  output reg [3:0] byte_en, 
  output reg [31:0] aligned_data 
);

  always @(*) begin
    byte_en = 4'b0000;
    aligned_data = 32'b0;

    if (mem_wr) begin
      aligned_data = raw_data << {addr_lsb, 3'b000};

      // 2. Geração da Máscara (Byte Enable)
      case (mem_size)
        2'b00: byte_en = 4'b0001 << addr_lsb; // Store Byte 
        2'b01: byte_en = 4'b0011 << addr_lsb; // Store Half 
        2'b10: byte_en = 4'b1111;             // Store Word 
        default: byte_en = 4'b0000;
      endcase
    end
  end
endmodule