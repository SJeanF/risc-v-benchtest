module imm_extend (
  input wire [31:7] inst,
  input wire [2:0] imm_src,
  output reg [31:0] imm_ext
);
  
  always @(*) begin
    case (imm_src)
      3'b000: imm_ext = {{20{inst[31]}}, inst[31: 20]};                                           //tipo I
      3'b001: imm_ext = {{20{inst[31]}}, inst[31:25], inst[11:7]};                                //tipo S
      3'b010: imm_ext = {{20{inst[31]}}, inst[7], inst[30:25], inst[11:8], 1'b0};                 //tipo B
      3'b011: imm_ext = {{12{inst[31]}}, inst[19:12], inst[20], inst[30: 21], 1'b0};              //tipo J
      3'b100: imm_ext = {inst[31: 12], 12'b0};                                                    //tipo U
      default: imm_ext = 32'b0;
    endcase
  end

endmodule