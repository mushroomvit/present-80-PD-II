library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity r1_present is
    port(
        state        : in  std_logic_vector(63 downto 0);
        key          : in  std_logic_vector(79 downto 0);
        clk          : in  std_logic;
        start        : in  std_logic;
        cypher_state : out std_logic_vector(63 downto 0)
    );
end r1_present;

architecture behavioral of r1_present is

    signal done, load, active, last : std_logic;
    signal round_count : unsigned(4 downto 0);

    signal state_out : std_logic_vector(63 downto 0);
    signal round_state : std_logic_vector(63 downto 0);
    signal round_key : std_logic_vector(79 downto 0);

    -- Registradores de estado e chave
    signal state_reg_in : std_logic_vector(63 downto 0) := (others => '0');
    signal key_reg_in   : std_logic_vector(79 downto 0) := (others => '0');

    signal cipher_reg : std_logic_vector(63 downto 0) := (others => '0');

begin

    ctrl_inst: entity work.ctrl
        port map(
            start     => start,
            clk       => clk,
            done      => done,
            load      => load,
            active    => active,
            round_cnt => round_count,
            last => last
        );

    po_inst: entity work.po
        port map(
            state      => state_reg_in,
            key        => key_reg_in,
            count      => round_count,
            selec_out  => last,
            round_state => round_state,
            round_key  => round_key,
            state_out  => state_out
        );

    -- Registradores da unidade operativa
    process(clk)
    begin
        if rising_edge(clk) then

            if load = '1' then
                state_reg_in <= state;
                key_reg_in   <= key;

            elsif active = '1' then
                state_reg_in <= round_state;
                key_reg_in   <= round_key;

            end if;

            if last = '1' then
                cipher_reg <= state_out;
            end if;

        end if;
    end process;

    cypher_state <= cipher_reg;

end behavioral;