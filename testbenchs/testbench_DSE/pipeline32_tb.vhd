library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity pipeline32_tb is
end pipeline32_tb;

architecture sim of pipeline32_tb is

    signal plaintext   : std_logic_vector(63 downto 0) := (others => '0');
    signal masterkey  : std_logic_vector(79 downto 0) := (others => '0');
    signal cyphertext : std_logic_vector(63 downto 0);

    signal clk      : std_logic := '0';
    signal rst      : std_logic := '0';
    signal valid_in : std_logic := '0';

    constant CLK_PERIOD : time := 10 ns;

begin

    -- DUT
    dut: entity work.pipeline32_present
        port map (
            clk          => clk,
            rst          => rst,
            state        => plaintext,
            key          => masterkey,
            valid_in     => valid_in,
            cypher_state => cyphertext
        );

    -- Clock
    clk <= not clk after CLK_PERIOD / 2;

    stim_proc: process
        variable test_count  : integer := 0;
        variable error_count : integer := 0;
    begin

        report "--- INICIANDO TESTES PIPELINE32 PRESENT ---"
            severity note;

        --------------------------------------------------
        -- RESET
        --------------------------------------------------

        rst <= '1';
        valid_in <= '0';

        wait until rising_edge(clk);
        wait until rising_edge(clk);

        wait until falling_edge(clk);
        rst <= '0';

        --------------------------------------------------
        -- TESTE 1
        --------------------------------------------------

        plaintext <= x"0000000000000000";
        masterkey <= x"00000000000000000000";
        valid_in <= '1';

        -- Amostragem da entrada
        wait until rising_edge(clk);

        wait until falling_edge(clk);
        valid_in <= '0';

        -- Latencia da pipeline: 33 ciclos
        for i in 1 to 33 loop
            wait until rising_edge(clk);
        end loop;

        wait for 1 ns;

        test_count := test_count + 1;

        if cyphertext = x"5579C1387B228445" then
            report "Teste 1: PASSOU"
                severity note;
        else
            error_count := error_count + 1;

            report "Teste 1: FALHOU - Esperado: 5579C1387B228445 - Obtido: " &
                   to_hstring(cyphertext)
                severity error;
        end if;

        wait for CLK_PERIOD;


        --------------------------------------------------
        -- TESTE 2
        --------------------------------------------------

        plaintext <= x"FFFFFFFFFFFFFFFF";
        masterkey <= x"FFFFFFFFFFFFFFFFFFFF";
        valid_in <= '1';

        -- Amostragem da entrada
        wait until rising_edge(clk);

        wait until falling_edge(clk);
        valid_in <= '0';

        -- Latencia da pipeline: 33 ciclos
        for i in 1 to 33 loop
            wait until rising_edge(clk);
        end loop;

        wait for 1 ns;

        test_count := test_count + 1;

        if cyphertext = x"3333DCD3213210D2" then
            report "Teste 2: PASSOU"
                severity note;
        else
            error_count := error_count + 1;

            report "Teste 2: FALHOU - Esperado: 3333DCD3213210D2 - Obtido: " &
                   to_hstring(cyphertext)
                severity error;
        end if;

        wait for CLK_PERIOD;


        --------------------------------------------------
        -- TESTE 3
        --------------------------------------------------

        plaintext <= x"FFFFFFFFFFFFFFFF";
        masterkey <= x"00000000000000000000";
        valid_in <= '1';

        -- Amostragem da entrada
        wait until rising_edge(clk);

        wait until falling_edge(clk);
        valid_in <= '0';

        -- Latencia da pipeline: 33 ciclos
        for i in 1 to 33 loop
            wait until rising_edge(clk);
        end loop;

        wait for 1 ns;

        test_count := test_count + 1;

        if cyphertext = x"A112FFC72F68417B" then
            report "Teste 3: PASSOU"
                severity note;
        else
            error_count := error_count + 1;

            report "Teste 3: FALHOU - Esperado: A112FFC72F68417B - Obtido: " &
                   to_hstring(cyphertext)
                severity error;
        end if;

        wait for CLK_PERIOD;


        --------------------------------------------------
        -- TESTE 4
        --------------------------------------------------

        plaintext <= x"0000000000000000";
        masterkey <= x"FFFFFFFFFFFFFFFFFFFF";
        valid_in <= '1';

        -- Amostragem da entrada
        wait until rising_edge(clk);

        wait until falling_edge(clk);
        valid_in <= '0';

        -- Latencia da pipeline: 33 ciclos
        for i in 1 to 33 loop
            wait until rising_edge(clk);
        end loop;

        wait for 1 ns;

        test_count := test_count + 1;

        if cyphertext = x"E72C46C0F5945049" then
            report "Teste 4: PASSOU"
                severity note;
        else
            error_count := error_count + 1;

            report "Teste 4: FALHOU - Esperado: E72C46C0F5945049 - Obtido: " &
                   to_hstring(cyphertext)
                severity error;
        end if;


        --------------------------------------------------
        -- RELATORIO FINAL
        --------------------------------------------------

        report "--- RESULTADO FINAL ---"
            severity note;

        report "Total: " &
            integer'image(test_count)
            severity note;

        report "Testes com erro: " &
            integer'image(error_count)
            severity note;

        if error_count = 0 then
            report "TODOS PASSARAM"
                severity note;
        else
            report "EXISTEM TESTES COM FALHA"
                severity error;
        end if;

        wait;

    end process;

end sim;