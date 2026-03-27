library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decoder_7seg_state is
    port(
        state_num : in unsigned(1 downto 0);
        hex       : out std_logic_vector(6 downto 0)
    );
end entity;

architecture rtl of decoder_7seg_state is
begin
    process(state_num)
    begin
        case state_num is
            when "00" => hex <= "0001000"; -- RED = "A"
            when "01" => hex <= "0000010"; -- GREEN = "6"
            when "10" => hex <= "1000000"; -- ORANGE = "0"
            when "11" => hex <= "0001100"; -- PED = "P"
            when others => hex <= "1111111";
        end case;
    end process;
end architecture;
