# ==========================================================================
# BUSCA BINARIA 
# ==========================================================================
# COMO MODIFICAR O TESTE
#   Edite apenas a secao .data logo abaixo:
#     - v            : elementos do vetor, em ORDEM CRESCENTE (qualquer tamanho)
#     - search_value : valor a ser procurado
#
#   O tamanho do vetor e calculado AUTOMATICAMENTE pelo programa, entao nao
#   ha indice para atualizar. Em troca, respeite estas duas regras:
#     1. left_index fica LOGO DEPOIS de v (nada entre os dois) e vale 0.
#     2. v precisa estar em ordem crescente (pre-requisito da busca binaria).
#
#   Depois de editar: monte de novo e gere outra vez o .hex de instrucoes E o
#   .hex de dados (o vetor novo precisa ser carregado na memoria de dados).
#
# AVISO SOBRE A PILHA
#   A linha marcada 'addi sp, zero, 384' define o topo da pilha. Ele precisa
#   ficar DENTRO da memoria de dados e DEPOIS do fim do .data (que ocupa
#   4*(n+2) bytes para n elementos). Com 384 o vetor pode ter ate ~90
#   elementos; para vetores maiores, aumente esse valor (multiplo de 4).
#
# COMO O TESTBENCH SABE QUE O PROGRAMA TERMINOU: registrador a4
#     a4 = 0  -> ainda executando
#     a4 = 1  -> terminou, valor ENCONTRADO      (a0 = indice)
#     a4 = 2  -> terminou, valor NAO encontrado  (a0 = -1)
#   O valor procurado fica em a3 durante toda a execucao.
# ==========================================================================
.data
    v:            .word 0, 4, 6, 8, 23, 75, 88, 100   # <-- EDITE: vetor em ordem crescente
    left_index:   .word 0                              # NAO MOVER: fica logo apos v (marca o fim do vetor)
    search_value: .word 100                            # <-- EDITE: valor procurado

.text
.globl main

main:
    addi sp, zero, 384          # <-- topo da pilha (ver AVISO acima)

    la   a0, v                  # a0 = endereco do vetor

    la   a1, left_index
    lw   a1, (a1)               # a1 = l = 0

    # r = (numero de elementos) - 1, calculado pelo layout da memoria:
    # left_index vem logo depois do ultimo elemento de v, entao
    # (&left_index - &v) / 4 = numero de elementos
    la   a2, left_index
    sub  a2, a2, a0             # bytes ocupados pelo vetor
    srli a2, a2, 2              # numero de elementos
    addi a2, a2, -1             # a2 = r = n - 1

    la   a3, search_value
    lw   a3, (a3)               # a3 = valor buscado

    jal  ra, bs                 # binary_search(v, l, r, val)

    # ---- sinaliza o fim em a4 (o testbench observa este registrador) ----
    li   t0, -1
    beq  a0, t0, falha          # a0 == -1 -> nao encontrou
    li   a4, 1                  # a4 = 1: ENCONTRADO (a0 = indice)
    j    end
falha:
    li   a4, 2                  # a4 = 2: NAO ENCONTRADO (a0 = -1)
    j    end

bs:
    # a1 = l | a2 = r | s0 = m | t0 = v[m]
    blt  a2, a1, failue_case    # indices se cruzaram

    sub  s0, a2, a1             # m = l + (r - l) / 2
    srli s0, s0, 1
    add  s0, s0, a1

    slli t0, s0, 2              # t0 = v[m]
    add  t0, a0, t0
    lw   t0, 0(t0)

    beq  a3, t0, base_case      # igual
    blt  a3, t0, left_side      # menor -> esquerda
    bgt  a3, t0, right_side     # maior -> direita
    # (uma das tres comparacoes sempre desvia)

left_side:
    addi a2, s0, -1             # r = m - 1
    addi sp, sp, -4
    sw   ra, (sp)               # salva ra
    jal  ra, bs                 # binary_search(v, l, m - 1, val)
    lw   ra, (sp)               # restaura ra
    addi sp, sp, 4
    ret

right_side:
    addi a1, s0, 1              # l = m + 1
    addi sp, sp, -4
    sw   ra, (sp)
    jal  ra, bs                 # binary_search(v, m + 1, r, val)
    lw   ra, (sp)
    addi sp, sp, 4
    ret

base_case:
    mv   a0, s0                 # retorna o indice
    ret

failue_case:
    li   a0, -1                 # retorna -1
    ret

end:
    j    end                    # fim: laco infinito