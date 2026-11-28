library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Controle da arquitetura de 4 rodadas por ciclo.
-- 31 rodadas = 7 ciclos de 4 rodadas + 1 ciclo final de 3 rodadas + pos-processamento.
-- round_cnt vale 1, 5, 9, 13, 17, 21, 25, 29 (numero da primeira rodada de cada ciclo).

entity ctrl is
    port(
        start     : in  std_logic;
        clk       : in  std_logic;
        done      : out std_logic;
        load      : out std_logic;
        active    : out std_logic;
        last      : out std_logic;
        round_cnt : out unsigned(4 downto 0)
    );
end ctrl;

architecture behavioral of ctrl is

    type state_type is (IDLE, PROCESS_DATA, FINISH);

    signal current_state : state_type := IDLE;
    signal next_state    : state_type;

    signal cnt      : unsigned(4 downto 0) := (others => '0');
    signal next_cnt : unsigned(4 downto 0);

begin

    -- Registradores de estado e contador
    process(clk)
    begin
        if rising_edge(clk) then
            current_state <= next_state;
            cnt <= next_cnt;
        end if;
    end process;

    round_cnt <= cnt;

    -- Saidas de controle
    load   <= '1' when (current_state = IDLE and start = '1') else '0';
    active <= '1' when current_state = PROCESS_DATA else '0';
    last   <= '1' when (current_state = PROCESS_DATA and cnt = 29) else '0';
    done   <= '1' when current_state = FINISH else '0';

    -- Logica combinacional da FSM
    process(current_state, start, cnt)
    begin

        next_state <= current_state;
        next_cnt   <= cnt;

        case current_state is

            when IDLE =>
                next_cnt <= "00000";

                if start = '1' then
                    next_state <= PROCESS_DATA;
                    next_cnt   <= "00001";
                end if;

            when PROCESS_DATA =>
                if cnt < 29 then
                    next_cnt <= cnt + 4;   -- 4 rodadas por ciclo
                else
                    next_state <= FINISH;  -- cnt = 29: ultimo ciclo (rodadas 29, 30, 31 + pos)
                end if;

            when FINISH =>
                next_state <= IDLE;
                next_cnt   <= "00000";

            when others =>
                next_state <= IDLE;
                next_cnt   <= "00000";

        end case;

    end process;

end behavioral;