module control_unit (
  input wire [6:0] op,
  input wire [2:0] funct_3,
  input wire [6:0] funct_7,
  input wire zero,
  input wire a_lt_b,
  input wire a_ltu_b,
  output reg [1:0] pc_src,
  output reg [1:0] result_src,
  output reg mem_wr,
  output reg [1:0] store_size,
  output reg [1:0] load_size,
  output reg load_signed,
  output reg [3:0] alu_ctrl,
  output reg alu_src_a,
  output reg alu_src_b,
  output reg [2:0] imm_src,
  output reg reg_wr
);

  always @(*) begin
    // ========== valores padrão: nenhuma escrita, ALU soma ==========
    pc_src      = 2'b00;
    result_src  = 2'b00;
    mem_wr      = 1'b0;
    store_size  = 2'b10;
    load_size   = 2'b10;
    load_signed = 1'b1;
    alu_ctrl    = 4'b0000;
    alu_src_a   = 1'b0;
    alu_src_b   = 1'b0;
    imm_src     = 3'b000;
    reg_wr      = 1'b0;

    case (op)

      // ========================= tipo R =========================
      7'b0110011: begin
        case (funct_7)
          7'h00: begin
            case (funct_3)
              3'h0: begin alu_ctrl = 4'b0000; reg_wr = 1'b1; end   // add
              3'h1: begin alu_ctrl = 4'b0111; reg_wr = 1'b1; end   // sll
              3'h2: begin alu_ctrl = 4'b0101; reg_wr = 1'b1; end   // slt
              3'h3: begin alu_ctrl = 4'b0110; reg_wr = 1'b1; end   // sltu
              3'h4: begin alu_ctrl = 4'b0100; reg_wr = 1'b1; end   // xor
              3'h5: begin alu_ctrl = 4'b1000; reg_wr = 1'b1; end   // srl
              3'h6: begin alu_ctrl = 4'b0011; reg_wr = 1'b1; end   // or
              3'h7: begin alu_ctrl = 4'b0010; reg_wr = 1'b1; end   // and
            endcase
          end
          7'h20: begin
            case (funct_3)
              3'h0: begin alu_ctrl = 4'b0001; reg_wr = 1'b1; end   // sub
              3'h5: begin alu_ctrl = 4'b1001; reg_wr = 1'b1; end   // sra
              default: ;                                           // inválido: mantém o padrão
            endcase
          end
          default: ;                                               // funct7 inválido
        endcase
      end

      // ================== tipo I (aritmética com imediato) ==================
      7'b0010011: begin
        alu_src_b = 1'b1;
        case (funct_3)
          3'h0: begin alu_ctrl = 4'b0000; reg_wr = 1'b1; end       // addi
          3'h1: begin alu_ctrl = 4'b0111; reg_wr = 1'b1; end       // slli
          3'h2: begin alu_ctrl = 4'b0101; reg_wr = 1'b1; end       // slti
          3'h3: begin alu_ctrl = 4'b0110; reg_wr = 1'b1; end       // sltiu
          3'h4: begin alu_ctrl = 4'b0100; reg_wr = 1'b1; end       // xori
          3'h5: begin
            case (funct_7)
              7'h00: begin alu_ctrl = 4'b1000; reg_wr = 1'b1; end  // srli
              7'h20: begin alu_ctrl = 4'b1001; reg_wr = 1'b1; end  // srai
              default: ;                                           // funct7 inválido
            endcase
          end
          3'h6: begin alu_ctrl = 4'b0011; reg_wr = 1'b1; end       // ori
          3'h7: begin alu_ctrl = 4'b0010; reg_wr = 1'b1; end       // andi
        endcase
      end

      // ========================= loads =========================
      7'b0000011: begin
        alu_src_b  = 1'b1;
        result_src = 2'b01;
        case (funct_3)
          3'h0: begin load_size = 2'b00;                     reg_wr = 1'b1; end  // lb
          3'h1: begin load_size = 2'b01;                     reg_wr = 1'b1; end  // lh
          3'h2: begin load_size = 2'b10;                     reg_wr = 1'b1; end  // lw
          3'h4: begin load_size = 2'b00; load_signed = 1'b0; reg_wr = 1'b1; end  // lbu
          3'h5: begin load_size = 2'b01; load_signed = 1'b0; reg_wr = 1'b1; end  // lhu
          default: ;                                                              // funct3 inválido
        endcase
      end

      // ========================= stores =========================
      7'b0100011: begin
        alu_src_b = 1'b1;
        imm_src   = 3'b001;
        case (funct_3)
          3'h0: begin store_size = 2'b00; mem_wr = 1'b1; end   // sb
          3'h1: begin store_size = 2'b01; mem_wr = 1'b1; end   // sh
          3'h2: begin store_size = 2'b10; mem_wr = 1'b1; end   // sw
          default: ;                                           // funct3 inválido
        endcase
      end

      // ========================= desvios =========================
      7'b1100011: begin
        imm_src  = 3'b010;
        alu_ctrl = 4'b0001;                                    // compara por subtração
        case (funct_3)
          3'h0: pc_src = zero    ? 2'b01 : 2'b00;              // beq
          3'h1: pc_src = zero    ? 2'b00 : 2'b01;              // bne
          3'h4: pc_src = a_lt_b  ? 2'b01 : 2'b00;              // blt
          3'h5: pc_src = a_lt_b  ? 2'b00 : 2'b01;              // bge
          3'h6: pc_src = a_ltu_b ? 2'b01 : 2'b00;              // bltu
          3'h7: pc_src = a_ltu_b ? 2'b00 : 2'b01;              // bgeu
          default: ;                                           // funct3 = 2 ou 3: não desvia
        endcase
      end

      // ========================= jal =========================
      7'b1101111: begin
        alu_src_b  = 1'b1;
        result_src = 2'b10;                                    // rd = PC+4
        reg_wr     = 1'b1;
        pc_src     = 2'b01;                                    // PC = PC + imm
        imm_src    = 3'b011;
      end

      // ========================= jalr =========================
      7'b1100111: begin
        alu_src_b  = 1'b1;
        result_src = 2'b10;                                    // rd = PC+4
        reg_wr     = 1'b1;
        pc_src     = 2'b10;                                    // PC = rs1 + imm
      end

      // ========================= lui =========================
      7'b0110111: begin
        result_src = 2'b11;
        reg_wr     = 1'b1;
        imm_src    = 3'b100;
      end

      // ========================= auipc =========================
      7'b0010111: begin
        alu_src_a = 1'b1;
        alu_src_b = 1'b1;
        reg_wr    = 1'b1;
        imm_src   = 3'b100;
      end

      default: ;   // opcode desconhecido: nenhuma escrita
    endcase
  end

endmodule