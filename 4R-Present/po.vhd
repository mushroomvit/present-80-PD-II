library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Parte operativa: 4 rodadas de cifra encadeadas + pos-processamento + mux de saida.
-- O pos-processamento opera sobre a saida da 3a rodada (state_r3 / key_r3), que no
-- ultimo ciclo (rodadas 29, 30, 31) e a saida da rodada 31 com K32. A 4a rodada nesse
-- ciclo e calculada mas descartada pelo mux.

entity po is
    port(
        state       : in  std_logic_vector(63 downto 0);
        key         : in  std_logic_vector(79 downto 0);
        count       : in  unsigned(4 downto 0);
        selec_out   : in  std_logic;

        round_state : out std_logic_vector(63 downto 0);
        round_key   : out std_logic_vector(79 downto 0);
        state_out   : out std_logic_vector(63 downto 0)
    );
end po;

architecture behavioral of po is

    signal state_r1, state_r2, state_r3, state_r4 : std_logic_vector(63 downto 0);
    signal key_r1,   key_r2,   key_r3,   key_r4   : std_logic_vector(79 downto 0);

    signal count1, count2, count3 : unsigned(4 downto 0);

    signal state_pos_out : std_logic_vector(63 downto 0);

begin

    -- Contadores das rodadas seguintes dentro do mesmo ciclo
    count1 <= count + 1;
    count2 <= count + 2;
    count3 <= count + 3;

    -- Rodada 1 do ciclo
    round1: entity work.top
        port map(
            state     => state,
            key       => key,
            count     => count,
            new_state => state_r1,
            next_key  => key_r1
        );

    -- Rodada 2 do ciclo
    round2: entity work.top
        port map(
            state     => state_r1,
            key       => key_r1,
            count     => count1,
            new_state => state_r2,
            next_key  => key_r2
        );

    -- Rodada 3 do ciclo
    round3: entity work.top
        port map(
            state     => state_r2,
            key       => key_r2,
            count     => count2,
            new_state => state_r3,
            next_key  => key_r3
        );

    -- Rodada 4 do ciclo
    round4: entity work.top
        port map(
            state     => state_r3,
            key       => key_r3,
            count     => count3,
            new_state => state_r4,
            next_key  => key_r4
        );

    -- Pos-processamento (sobre a saida da 3a rodada)
    pos_inst: entity work.pos
        port map(
            state     => state_r3,
            key       => key_r3,
            new_state => state_pos_out
        );

    -- Valores que retornam aos registradores da top-level
    round_state <= state_r4;
    round_key   <= key_r4;

    -- Selecao da saida
    state_out <= state_pos_out when selec_out = '1'
                 else state_r4;

end behavioral;
