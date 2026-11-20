`timescale 1ns / 1ps
module cpu_tb;

    // ------------------------- CONFIGURAÇÃO --------------------------------
    parameter CONFERIR        = 1;       // 1 = compara com o gabarito | 0 = só mostra o resultado
    parameter INDICE_ESPERADO = 7;       // índice esperado (use -1 se o valor NÃO está no vetor)
    parameter LIMITE_CICLOS   = 50000;   // desiste se o programa não terminar até aqui
    // -----------------------------------------------------------------------

    reg clk;
    reg rst;
    integer ciclos;
    integer obtido;

    risc_v_cpu uut (
        .clk(clk),
        .rst(rst)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("./testes/cpu_ondas_busca.vcd");   // o diretório precisa existir
        $dumpvars(0, cpu_tb);
    end

    initial begin
        // ---------------- Reset ----------------
        clk = 0;
        rst = 1;
        repeat (2) @(posedge clk);
        @(negedge clk);
        rst = 0;

        // ------- Espera o programa sinalizar o fim em a4 (x14) -------
        ciclos = 0;
        while (uut.reg_file.regs[14] !== 32'd1 &&
                uut.reg_file.regs[14] !== 32'd2 &&
                ciclos < LIMITE_CICLOS) begin
            @(negedge clk);
            ciclos = ciclos + 1;
        end

        if (uut.reg_file.regs[14] !== 32'd1 && uut.reg_file.regs[14] !== 32'd2) begin
            $display("❌ TIMEOUT: o programa não terminou em %0d ciclos (a4 = %0d).", LIMITE_CICLOS, uut.reg_file.regs[14]);
            $display("   Veja o PC no GTKWave para descobrir onde ele travou.");
            $stop;
            $finish;
        end

        // ---------------- Exibindo o resultado ----------------
        $display("------------------------------------------------");
        $display("Valor procurado (a3) : %0d", $signed(uut.reg_file.regs[13]));

        if (uut.reg_file.regs[14] === 32'd1) begin
            $display("valor encontrado no indice %0d", uut.reg_file.regs[10]);
            obtido = uut.reg_file.regs[10];
        end else begin
            $display("não foi possivel encontrar o valor procurado");
            obtido = -1;
        end

        $display("(programa terminou em %0d ciclos)", ciclos);
        $display("------------------------------------------------");

        // ---------------- Conferência com o gabarito ----------------
        if (CONFERIR) begin
            if (obtido == INDICE_ESPERADO)
                $display("✅ OK: o resultado bate com o gabarito (%0d).", INDICE_ESPERADO);
            else begin
                $display("❌ DIVERGÊNCIA: esperado %0d | obtido %0d", INDICE_ESPERADO, obtido);
                $stop;
            end
        end

        $finish;
    end

endmodule