library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity traffic_fsm is
    port(
        clk        : in  std_logic;
        tick       : in  std_logic;
        ped_req    : in  std_logic;

        red        : out std_logic;
        green      : out std_logic;

        state_num  : out unsigned(1 downto 0);
        disp_unit  : out unsigned(3 downto 0);
        disp_tens  : out unsigned(3 downto 0)
    );
end entity;

architecture rtl of traffic_fsm is

    type state_t is (S_RED, S_GREEN, S_ORANGE, S_PED);

    signal state, next_state : state_t := S_RED;
    signal sec_counter, next_counter : integer range 0 to 99 := 14;

    signal unit_digit : integer range 0 to 9;
    signal ten_digit  : integer range 0 to 9;
	 
	 
    signal ped_latched : std_logic := '0';
    signal ped_prev    : std_logic := '0';


begin

    ------------------------------------------------------------------
    -- PROCESS SYNCHRONE
    ------------------------------------------------------------------
process(clk)
begin
    if rising_edge(clk) then
        state       <= next_state;
        sec_counter <= next_counter;

        -- mémorisation de l'état précédent du bouton
        ped_prev <= ped_req;

        -- latch du bouton UNIQUEMENT en ORANGE
        if state = S_ORANGE then
            if ped_req = '1' and ped_prev = '0' then
                ped_latched <= '1';  -- appui détecté
            end if;
        else
            ped_latched <= '0';     -- reset hors ORANGE
        end if;
    end if;
end process;



    ------------------------------------------------------------------
    -- FSM + COMPTEUR
    ------------------------------------------------------------------
    process(state, sec_counter, ped_latched , tick)
    begin
        next_state   <= state;
        next_counter <= sec_counter;

        if tick = '1' then
            case state is

                when S_RED =>
                    if sec_counter = 0 then
                        next_state   <= S_GREEN;
                        next_counter <= 20;
                    else
                        next_counter <= sec_counter - 1;
                    end if;

                when S_GREEN =>
                    if sec_counter = 0 then
                        next_state   <= S_ORANGE;
                        next_counter <= 4;
                    else
                        next_counter <= sec_counter - 1;
                    end if;

                when S_ORANGE =>
                    if sec_counter = 0 then
                        if ped_latched  = '1' then
                            next_state   <= S_PED;
                            next_counter <= 19;
                        else
                            next_state   <= S_RED;
                            next_counter <= 14;
                        end if;
                    else
                        next_counter <= sec_counter - 1;
                    end if;

                when S_PED =>
                    if sec_counter = 0 then
                        next_state   <= S_RED;
                        next_counter <= 14;
                    else
                        next_counter <= sec_counter - 1;
                    end if;

            end case;
        end if;
    end process;

    ------------------------------------------------------------------
    -- AFFICHAGE
    ------------------------------------------------------------------
    unit_digit <= sec_counter mod 10;
    ten_digit  <= sec_counter / 10;

    disp_unit <= to_unsigned(unit_digit, 4);
    disp_tens <= to_unsigned(ten_digit, 4);

    ------------------------------------------------------------------
    -- ÉTAT
    ------------------------------------------------------------------
    with state select
        state_num <=
            "00" when S_RED,
            "01" when S_GREEN,
            "10" when S_ORANGE,
            "11" when S_PED;

    ------------------------------------------------------------------
    -- LED
    ------------------------------------------------------------------
    red   <= '1' when (state = S_RED or state = S_PED or state = S_ORANGE) else '0';
    green <= '1' when (state = S_GREEN or state = S_ORANGE) else '0';

end architecture;
