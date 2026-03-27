library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity clk_divider is
    port(
        clk_in  : in  std_logic;  -- horloge 50 MHz
        clk_out : out std_logic   -- tick 1 Hz
    );
end entity;

architecture rtl of clk_divider is
    constant DIVISOR : integer := 50_000_000; -- 50 MHz / 1 Hz
    signal count : integer range 0 to DIVISOR-1 := 0;
    signal tick_int : std_logic := '0';
begin

    process(clk_in)
    begin
        if rising_edge(clk_in) then
            if count = DIVISOR-1 then
                count <= 0;
                tick_int <= '1';
            else
                count <= count + 1;
                tick_int <= '0';
            end if;
        end if;
    end process;

    clk_out <= tick_int;

end architecture;
