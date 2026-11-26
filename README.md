# Processador RISC-V (RV32I) Single-Cycle em Verilog

Implementação em Verilog de um processador de 32 bits baseado na arquitetura **RISC-V (conjunto de instruções RV32I)**, projetado sob o modelo **Single-Cycle** (ciclo único) e arquitetura **Harvard** (memórias de instruções e de dados separadas).

O projeto inclui uma bancada de testes auto-verificável (_Self-Checking Testbench_) validada através da execução recursiva de um algoritmo de **Busca Binária** em Assembly RISC-V.

## 📁 Estrutura de Diretórios

```
.
├── benchs/
│   └── testbench.v               # Testbench auto-verificável (módulo cpu_tb)
├── componentes/
│   ├── risc_v_cpu.v              # Módulo principal (Top-Level) que integra o datapath e controle
│   ├── control_unit.v            # Unidade de controle (decodifica op, funct3 e funct7)
│   ├── alu.v                     # ULA (aritmética, lógica, shifts e flags de comparação)
│   ├── register_file.v           # Banco de registradores (x0 a x31)
│   ├── imm_extend.v              # Extensor de imediato (tipos I, S, B, J e U)
│   ├── program_counter.v         # Registrador do PC
│   ├── adder_32_bits.v           # Somador de 32 bits (PC+4 e PC+imediato)
│   ├── mux_1_in.v                # Multiplexador 2:1
│   ├── mux_2_in.v                # Multiplexador 4:1
│   ├── instruction_mem.v         # Memória de instruções (ROM - 256 palavras de 32 bits)
│   ├── data_memory.v             # Memória de dados (RAM - 1024 palavras de 32 bits, escrita por byte)
│   ├── store_formatter.v         # Alinha o dado e gera os byte enables dos stores (sb/sh/sw)
│   └── load_formatter.v          # Seleciona byte/meia palavra e estende o sinal nos loads
├── programas/
│   ├── busca_binaria.asm         # Código-fonte em Assembly RISC-V da busca binária
│   ├── busca_binaria.c           # Versão em C do algoritmo (referência)
│   ├── busca_binaria.hex         # Código de máquina das instruções (carregado na instruction_mem)
│   └── busca_binaria_data.hex    # Dados iniciais do vetor e parâmetros (carregado na data_memory)
├── testes/
│   ├── cpu.out                   # Binário compilado gerado pelo Icarus Verilog (ignorado pelo git)
│   └── cpu_ondas_busca.vcd       # Formas de onda geradas para o GTKWave (ignorado pelo git)
└── README.md

```

## ⚙️ Arquitetura e Instruções Suportadas

O processador opera com palavras e barramentos de 32 bits, executando o ciclo completo de busca, decodificação, execução, acesso à memória e escrita de volta (_Write-Back_) em um único pulso de clock.

### Principais Características do Datapath

- **Arquitetura Harvard:** Espaços de endereçamento independentes para instruções e dados, ambos indexados por palavra.
  - **Memória de instruções:** 256 palavras, a partir do endereço `0x00000000`.

  - **Memória de dados:** 1024 palavras, com escrita por byte. Endereços a partir de `0x00002000` têm esse deslocamento subtraído, então o `.data` montado em `0x2000` (como o RARS faz na configuração _Compact, Text at Address 0_) cai no início da memória. Endereços abaixo de `0x2000` são usados diretamente (é onde fica a pilha).

- **Cálculo de Desvios e Saltos:**
  - Fluxo sequencial padrão: $PC + 4$.

  - Desvios condicionais (_Branches_) e salto incondicional direto (`jal`): somador dedicado calculando $PC + \text{Imediato}$.

  - Salto indireto por registrador (`jalr` / `ret`): cálculo via ULA ($rs1 + \text{Imediato}$).

- **Banco de Registradores:** 32 registradores de uso geral (`x0` a `x31`), todos iniciados em zero, com `x0` fixo em zero e escrita síncrona na borda de subida do clock. O hardware não inicializa o `sp`: o próprio programa faz isso (`addi sp, zero, 384`).

- **Acesso à Memória:** os _formatters_ de store e load tratam os tamanhos byte, meia palavra e palavra, com extensão de sinal ou de zero nos loads.

### Conjuntos de Instruções (RV32I)

- **Tipo R (Aritmética e Lógica):** `add`, `sub`, `sll`, `slt`, `sltu`, `xor`, `srl`, `sra`, `or`, `and`

- **Tipo I (Imediatos, Leitura e Salto Indireto):** `addi`, `slti`, `sltiu`, `xori`, `ori`, `andi`, `slli`, `srli`, `srai`, `lb`, `lh`, `lw`, `lbu`, `lhu`, `jalr`

- **Tipo S (Escrita na Memória):** `sb`, `sh`, `sw`

- **Tipo B (Desvios Condicionais):** `beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu`

- **Tipo U (Imediatos Superiores):** `lui`, `auipc`

- **Tipo J (Salto Incondicional):** `jal`

Não implementadas: `fence`, `ecall`, `ebreak` e CSRs. Combinações inválidas de `funct3`/`funct7` e opcodes desconhecidos não escrevem em registrador nem na memória.

## 🛠️ Pré-requisitos

Para compilar, simular e visualizar os sinais do hardware, você precisará das seguintes ferramentas:

1. **Icarus Verilog** (`iverilog` e `vvp`) — Compilador e simulador Verilog.

2. **GTKWave** (`gtkwave`) — Visualizador de formas de onda (`.vcd`).

3. **RARS** _(Opcional)_ — Simulador RISC-V utilizado para montar códigos `.asm` e exportar os arquivos `.hex`.

### Instalação Rápida

- **Linux (Ubuntu/Debian):**

  ```
  sudo apt update && sudo apt install iverilog gtkwave

  ```

- **Windows (via Winget):**

  ```
  winget install bleyer.IcarusVerilog

  ```

- **macOS (via Homebrew):**

  ```
  brew install icarus-verilog gtkwave

  ```

## 🚀 Como Compilar e Simular

A partir da **pasta raiz** do projeto, execute:

1. **Compilar os módulos Verilog e o testbench:**

   ```
   iverilog -I ./componentes -o ./testes/cpu.out ./componentes/*.v ./benchs/testbench.v

   ```

2. **Executar a simulação:**

   ```
   vvp ./testes/cpu.out

   ```

### Saída Esperada no Terminal

O testbench monitora a execução e imprime automaticamente o resultado da busca binária e a comparação com o gabarito configurado:

```
VCD info: dumpfile ./testes/cpu_ondas_busca.vcd opened for output.
------------------------------------------------
Valor procurado (a3) : 100
valor encontrado no indice 7
(programa terminou em 79 ciclos)
------------------------------------------------
✅ OK: o resultado bate com o gabarito (7).

```

## 📊 Visualizando as Ondas no GTKWave

Após rodar a simulação com o `vvp`, abra o arquivo `.vcd` gerado para inspecionar o comportamento ciclo a ciclo:

```
gtkwave ./testes/cpu_ondas_busca.vcd

```

### Sinais Recomendados para Inspeção

1. No painel **SST** (canto superior esquerdo), expanda `cpu_tb` $\rightarrow$ `uut`.

2. Selecione e arraste para a janela de ondas:
   - `clk` e `rst` (referência de sincronismo).

   - `pc_res` (contador de programa — verifica o fluxo de $PC+4$ e desvios).

   - `curr_inst` (instrução de 32 bits buscada na memória).

   - `pc_src`, `reg_wr`, `alu_result` e `write_back_val` (decisões de controle e resultados do datapath).

3. Pressione o botão **Zoom Fit** (ícone da lupa com quadrado) na barra superior para enquadrar toda a simulação.

## 🧪 Metodologia de Verificação (Busca Binária)

O arquivo `benchs/testbench.v` implementa um **Self-Checking Testbench** que evita a necessidade de verificação manual exclusiva por formas de onda:

- **Protocolo de Término (`a4` / `x14`):**
  - `a4 == 0`: Programa ainda em execução.

  - `a4 == 1`: Busca concluída — valor **encontrado** (índice armazenado em `a0` / `x10`).

  - `a4 == 2`: Busca concluída — valor **não encontrado** (`a0 == -1`).

- **Proteção contra Loop Infinito:** Caso `a4` não seja atualizado dentro de `LIMITE_CICLOS` (padrão: `50000` ciclos), o testbench interrompe a simulação com uma mensagem de `TIMEOUT`.

- **Instruções exercitadas:** o programa usa `addi`, `auipc` (via `la`), `add`, `sub`, `slli`, `srli`, `lw`, `sw`, `beq`, `blt`, `jal` e `jalr` (via `ret`), além do `bgt`, que o montador expande para `blt`.

- **Personalizando os Testes:**
  1. Edite o vetor `v` (em ordem crescente) e `search_value` na seção `.data` de `programas/busca_binaria.asm`. O tamanho do vetor é calculado automaticamente pelo programa, mas `left_index` deve continuar logo depois de `v`.

  2. Monte o programa no RARS (_Settings → Memory Configuration → Compact, Text at Address 0_, que coloca o `.text` em `0x0` e o `.data` em `0x2000`) e exporte os novos arquivos `.hex` (instruções e dados).

  3. Atualize o parâmetro `INDICE_ESPERADO` em `benchs/testbench.v` (use `-1` se o valor não está no vetor) e execute a simulação novamente.

  > **Observações:** com o topo da pilha em `384` (`addi sp, zero, 384` no `.asm`), o vetor pode ter até cerca de 90 elementos. Para vetores maiores, aumente esse valor (múltiplo de 4; a memória de dados tem 4 KB). Os `.hex` do repositório estão completos com zeros (256 e 1024 linhas); arquivos menores funcionam, mas o `$readmemh` mostra o aviso `Not enough words in the file`, que é inofensivo.
