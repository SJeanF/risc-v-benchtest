module load_formatter (
  input wire [31:0] read_data, 
  input wire [1:0] addr_lsb,   
  input wire [1:0] load_size,    
  input wire load_signed,
  output reg [31:0] load_data  
);

  wire [31:0] shifted_data = read_data >> {addr_lsb, 3'b000};

  always @(*) begin
    case (load_size)
      3'b00: begin
         if (load_signed) load_data = {{24{shifted_data[7]}}, shifted_data[7:0]};    // lb  
         else load_data = {24'b0, shifted_data[7:0]};                                // lbu 
      end
      3'b01: begin
         if (load_signed) load_data = {{16{shifted_data[15]}}, shifted_data[15:0]}; // lh  
         else load_data = {16'b0, shifted_data[15:0]};                               // lhu 
      end
      3'b10: load_data = shifted_data;                                 // lw  
      default: load_data = 32'b0;
    endcase
  end

endmodule