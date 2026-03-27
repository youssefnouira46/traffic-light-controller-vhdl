library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity debounce is
    port(
        clk   : in  std_logic;   -- 50 MHz
        btn   : in  std_logic;   -- bouton actif HIGH
        clean : out std_logic
    );
end entity;

architecture rtl of debounce is
    constant MAX_COUNT : integer := 1_000_000; -- 20 ms @ 50 MHz
    signal counter    : integer range 0 to MAX_COUNT := 0;
    signal btn_sync0, btn_sync1 : std_logic := '0';
    signal btn_stable : std_logic := '0';
begin

    -- Synchronisation
    process(clk)
    begin
        if rising_edge(clk) then
            btn_sync0 <= btn;
            btn_sync1 <= btn_sync0;
        end if;
    end process;

    -- Debounce
    process(clk)
    begin
        if rising_edge(clk) then
            if btn_sync1 = btn_stable then
                counter <= 0;
            else
                if counter = MAX_COUNT then
                    btn_stable <= btn_sync1;
                    counter <= 0;
                else
                    counter <= counter + 1;
                end if;
            end if;
        end if;
    end process;

    clean <= btn_stable;

end architecture;
