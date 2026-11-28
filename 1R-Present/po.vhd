library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity po is
    port(
        state      : in  std_logic_vector(63 downto 0);
        key        : in  std_logic_vector(79 downto 0);
        count      : in  unsigned(4 downto 0);
        selec_out  : in  std_logic;

        round_state : out std_logic_vector(63 downto 0);
        round_key  : out std_logic_vector(79 downto 0);
        state_out  : out std_logic_vector(63 downto 0)
    );
end po;

architecture behavioral of po is

    signal state_round_out : std_logic_vector(63 downto 0);
    signal key_round_out   : std_logic_vector(79 downto 0);
    signal state_pos_out   : std_logic_vector(63 downto 0);

begin

    -- Execucao de uma rodada
    round_inst: entity work.top
        port map(
            state     => state,
            key       => key,
            count     => count,
            new_state => state_round_out,
            next_key  => key_round_out
        );

    -- Pos-processamento
    pos_inst: entity work.pos
        port map(
            state     => state_round_out,
            key       => key_round_out,
            new_state => state_pos_out
        );

    -- Valores que retornam aos registradores da top-level
    round_state <= state_round_out;
    round_key   <= key_round_out;

    -- Selecao da saida
    state_out <= state_pos_out when selec_out = '1'
                 else state_round_out;

end behavioral;