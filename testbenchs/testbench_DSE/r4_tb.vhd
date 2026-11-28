library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity r4_tb is
end r4_tb;

architecture sim of r4_tb is

    signal plaintext  : std_logic_vector(63 downto 0) := (others => '0');
    signal cyphertext : std_logic_vector(63 downto 0);
    signal masterkey  : std_logic_vector(79 downto 0) := (others => '0');

    signal clk   : std_logic := '0';
    signal start : std_logic := '0';

    constant CLK_PERIOD : time    := 10 ns;
    constant N_CYCLES   : integer := 8;   -- 7 ciclos de 4 rodadas + 1 ciclo de 3 rodadas com pos

begin

    -- DUT
    dut: entity work.r4_present
        port map (
            state        => plaintext,
            key          => masterkey,
            clk          => clk,
            start        => start,
            cypher_state => cyphertext
        );

    -- Clock
    clk <= not clk after CLK_PERIOD / 2;

    stim_proc: process

        variable test_count  : integer := 0;
        variable error_count : integer := 0;

        -- Converte 64 bits para string hexadecimal (funciona em VHDL-93 e VHDL-2008)
        function to_hex(v : std_logic_vector(63 downto 0)) return string is
            constant HEX : string(1 to 16) := "0123456789ABCDEF";
            variable result : string(1 to 16);
            variable nib    : std_logic_vector(3 downto 0);
        begin
            for i in 0 to 15 loop
                nib := v(63 - 4*i downto 60 - 4*i);
                if is_x(nib) then
                    result(i + 1) := 'X';
                else
                    result(i + 1) := HEX(to_integer(unsigned(nib)) + 1);
                end if;
            end loop;
            return result;
        end function;

        -- Executa um teste completo e verifica resultado E latencia (8 ciclos)
        procedure run_test(
            constant name     : in string;
            constant pt       : in std_logic_vector(63 downto 0);
            constant k        : in std_logic_vector(79 downto 0);
            constant expected : in std_logic_vector(63 downto 0)
        ) is
        begin
            plaintext <= pt;
            masterkey <= k;
            start     <= '1';

            -- Borda do load: FSM ve start='1' em IDLE e carrega state/key
            wait until rising_edge(clk);
            start <= '0';

            -- 8 ciclos: na 8a borda, last='1' e cipher_reg captura o resultado
            for i in 1 to N_CYCLES loop
                wait until rising_edge(clk);
            end loop;

            -- Deixa cipher_reg assentar
            wait for 1 ns;

            test_count := test_count + 1;

            if cyphertext = expected then
                report name & ": PASSOU"
                    severity note;
            else
                error_count := error_count + 1;
                report name & ": FALHOU - Esperado: " & to_hex(expected) &
                       " - Obtido: " & to_hex(cyphertext)
                    severity note;
            end if;

            -- FSM esta em FINISH; mais uma borda a devolve para IDLE
            wait until rising_edge(clk);
        end procedure;

    begin

        report "===================================="
            severity note;
        report "--- INICIANDO TESTES R4 PRESENT ---"
            severity note;
        report "===================================="
            severity note;

        -- Teste 1: plaintext 0, key 0
        run_test("Teste 1",
                 x"0000000000000000",
                 x"00000000000000000000",
                 x"5579C1387B228445");

        -- Teste 2: plaintext 1s, key 1s
        run_test("Teste 2",
                 x"FFFFFFFFFFFFFFFF",
                 x"FFFFFFFFFFFFFFFFFFFF",
                 x"3333DCD3213210D2");

        -- Teste 3: plaintext 1s, key 0
        run_test("Teste 3",
                 x"FFFFFFFFFFFFFFFF",
                 x"00000000000000000000",
                 x"A112FFC72F68417B");

        -- Teste 4: plaintext 0, key 1s
        run_test("Teste 4",
                 x"0000000000000000",
                 x"FFFFFFFFFFFFFFFFFFFF",
                 x"E72C46C0F5945049");

        --------------------------------------------------
        -- RESULTADO FINAL
        --------------------------------------------------

        report "===================================="
            severity note;

        report "--- RESULTADO FINAL ---"
            severity note;

        report "Total de testes: " &
            integer'image(test_count)
            severity note;

        report "Testes com erro: " &
            integer'image(error_count)
            severity note;

        if error_count = 0 then
            report "TODOS OS TESTES PASSARAM!"
                severity note;
        else
            report "EXISTEM TESTES COM FALHA!"
                severity note;
        end if;

        report "===================================="
            severity note;

        wait;

    end process;

end sim;