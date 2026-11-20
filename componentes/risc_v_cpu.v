module risc_v_cpu(
  input wire clk,
  input wire rst
);
  // ========== Declarando fios necessarios ==========
  
  //fios relacionados a atualização do program counter
  wire [31:0] pc_res;
  wire [31:0] pc_default;
  wire [31:0] pc_bj;
  wire [31:0] def_pc;

  //fio que carrega a instrução atual
  wire [31:0] curr_inst;

  //fios para slices da instrução
  wire [6:0] op;
  wire [2:0] funct_3;
  wire [6:0] funct_7;
  wire [4:0] rd;
  wire [4:0] rs1;
  wire [4:0] rs2;
  wire [24:0] imm_raw;

  //sinais de saida da unidade de controle
  wire mem_wr;
  wire reg_wr;
  wire load_signed;
  wire alu_src_a;
  wire alu_src_b;
  wire [1:0] pc_src;
  wire [2:0] imm_src;
  wire [3:0] alu_ctrl;
  wire [1:0] load_size;
  wire [1:0] result_src;
  wire [1:0] store_size;
  wire [31:0] formated_data;

  //sinais de entrdada da unidade de controle
  wire zero;
  wire a_lt_b;
  wire a_ltu_b;

  //fios de saida do banco de registradores
  wire [31:0] w_1;
  wire [31:0] w_2;

  //fio do imediato extendido
  wire [31:0] imm_extend;

  //fios que possuem valores de entradas selecionadas para a ALU
  wire [31:0] def_alu_a;
  wire [31:0] def_alu_b;

  //saida da ALU
  wire [31:0] alu_result;

  //saidas do formatador de armazenamento
  wire [3:0] byte_en;
  wire [31:0] aligned_data;
  wire [31:0] read_data;

  //valor selecionado para ser escrito no banco de registradores
  wire [31:0] write_back_val;

  // ========== Fazendo assign dos slices necessarios para execução da instrução ==========
  assign op = curr_inst[6:0];
  assign funct_3 = curr_inst[14:12];
  assign funct_7 = curr_inst[31:25];
  assign rd = curr_inst[11: 7];
  assign rs1 = curr_inst[19:15];
  assign rs2 = curr_inst[24:20];
  assign imm_raw = curr_inst[31: 7];

  // ========== Instanciando modulos do processador ==========
  // multiplexador que seleciona qual será o próximo pc
  mux_2_in pre_pc_mux (
    .a(pc_default),
    .b(pc_bj),
    .c(alu_result),
    .sel(pc_src),
    .out(def_pc)
  );

  // somador que calcula pc + imm para instruções tipo B e tipo J
  adder_32_bits branch_jump_adder (
    .a(pc_res),
    .b(imm_extend),
    .sum(pc_bj)
  );

  // program counter  
  program_counter main_pc (
    .clk(clk),
    .rst(rst),
    .pc(pc_res),
    .new_pc(def_pc)
  );
  
  // somador que calcula o pc + 3
  adder_32_bits pc_adder (
    .a(pc_res),
    .b(32'd4),
    .sum(pc_default)
  );
  
  // memória de intrução
  instruction_mem inst_mem (
    .inst_addr(pc_res),
    .inst_word(curr_inst)
  );

  // banco de registradores
  register_file reg_file (
    .clk(clk),
    .a_1(rs1),
    .a_2(rs2),
    .a_3(rd),
    .wr_en(reg_wr), 
    .w_wr(write_back_val), 
    .w_1(w_1),
    .w_2(w_2)
  );

  // extensor de imediato
  imm_extend imm_ext (
    .inst(imm_raw),
    .imm_src(imm_src),
    .imm_ext(imm_extend)
  );

  // unidade de controle
  control_unit ctrl_unit (
    .op(op),
    .funct_3(funct_3),
    .funct_7(funct_7),
    .zero(zero), 
    .a_lt_b(a_lt_b),
    .a_ltu_b(a_ltu_b),
    .pc_src(pc_src),            // sinal que seleciona a origem do proximo pc
    .result_src(result_src),    // sinal que seleciona a origem do valor que poderá ser escrito no registrador de destino
    .mem_wr(mem_wr),            // sinal que permite a escrita na memória de dados
    .store_size(store_size),    // sinal que seleciona o tamanho do dado que será escrito na memória de dados
    .load_size(load_size),      // sinal que seleciona o tamanho do dado que será lido da memória de dados
    .load_signed(load_signed),  // sinal que seleciona se o dado lido da memória possuirá sinal
    .alu_ctrl(alu_ctrl),        // sinal que seleciona a operação executada pela ALU 
    .alu_src_a(alu_src_a),      // sinal que seleciona a origem do operando A da ALU  
    .alu_src_b(alu_src_b),      // sinal que seleciona a origem do operando B da ALU
    .imm_src(imm_src),          // sinal que seleciona o tipo de imediato que será extendido pelo extensor de imediato
    .reg_wr(reg_wr)             // sinal que permite a escrita num registrador de destino
  );

  // multiplexador que seleciona a entrada A da ALU
  mux_1_in mux_src_a (
    .sel(alu_src_a),
    .a(w_1),
    .b(pc_res),
    .out(def_alu_a)
  );
  
  // multiplexador que selecioona a entrada B da ALU
  mux_1_in mux_src_b (
    .sel(alu_src_b),
    .a(w_2),
    .b(imm_extend),
    .out(def_alu_b)
  );

  // unidade lógica e aritmética
  alu main_alu (
    .alu_ctrl(alu_ctrl),
    .a(def_alu_a),
    .b(def_alu_b),
    .res(alu_result),
    .zero(zero),
    .a_lt_b(a_lt_b),
    .a_ltu_b(a_ltu_b)
  );

  // unidade responsável pela formatação do dado que será armazenado na memória de dados
  store_formatter st_formatter (
    .mem_wr(mem_wr),
    .mem_size(store_size),
    .addr_lsb(alu_result[1:0]),
    .raw_data(w_2),
    .byte_en(byte_en),
    .aligned_data(aligned_data)
  );

  // memória de dados
  data_memory data_mem (
    .clk(clk),
    .addr(alu_result),
    .word_wr(aligned_data),
    .byte_en(byte_en),
    .read_data(read_data)
  );

  // unidade que formata dado lido da memória de dados
  load_formatter lo_formatter (
    .read_data(read_data),
    .addr_lsb(alu_result[1:0]),
    .load_size(load_size),
    .load_signed(load_signed),
    .load_data(formated_data)
  );

  // multiplexador que seleciona a origem do dado que será escrito no registrador de destino da instrução
    mux_2_in write_back_mux (
    .sel(result_src),
    .a(alu_result),
    .b(formated_data), 
    .c(pc_default),
    .d(imm_extend),
    .out(write_back_val)
  );
endmodule
