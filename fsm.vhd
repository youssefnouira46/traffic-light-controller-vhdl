library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fsm is
    port(
        clk_50    : in  std_logic;
        btn_ped   : in  std_logic;

        red       : out std_logic;
        green     : out std_logic;

        HEX0      : out std_logic_vector(6 downto 0);
        HEX1      : out std_logic_vector(6 downto 0);
        HEX2      : out std_logic_vector(6 downto 0)
    );
end entity;

architecture structural of fsm is

    signal tick       : std_logic;
    

    signal state_num  : unsigned(1 downto 0);
    signal counter    : unsigned(3 downto 0);
    signal counter2   : unsigned(3 downto 0);
	 
	 signal btn_inv   : std_logic;
    signal clean_btn : std_logic;


	 signal red_signal       : std_logic;
    signal green_signal  : std_logic;

    signal hex0_sig   : std_logic_vector(6 downto 0);
    signal hex1_sig   : std_logic_vector(6 downto 0);
    signal hex2_sig   : std_logic_vector(6 downto 0);

begin




    btn_inv <= not btn_ped;  -- KEY active LOW → active HIGH



    -----------------------------------------------------------------------
    -- CLOCK DIVIDER
    -----------------------------------------------------------------------
    clk_div_inst : entity work.clk_divider
        port map(
            clk_in  => clk_50,
            clk_out => tick
        );
		  
	 -----------------------------------------------------------------------
    -- DEBOUNCE
    -----------------------------------------------------------------------	
	debounce_inst : entity work.debounce
    port map(
        clk   => clk_50,
        btn   => btn_inv,
        clean => clean_btn
    );

	


    -----------------------------------------------------------------------
    -- FSM
    -----------------------------------------------------------------------
    fsm_inst : entity work.traffic_fsm
        port map(
            clk        => clk_50,
            tick       => tick,
            ped_req    => clean_btn,
				
				red    => red_signal,
				green    => green_signal,

            state_num  => state_num,
            disp_unit  => counter,
            disp_tens  => counter2
        );

    -----------------------------------------------------------------------
    -- DECODAGE 7 SEGMENTS
    -----------------------------------------------------------------------
    decoder0_inst : entity work.decoder_7seg_state
        port map(
            state_num => state_num,
            hex       => hex0_sig
        );

    decoder1_inst : entity work.decoder_7seg
        port map(
            num => counter,
            hex => hex1_sig
        );

    decoder2_inst : entity work.decoder_7seg2
        port map(
            num => counter2,
            hex => hex2_sig
        );

    HEX0 <= hex0_sig;
    HEX1 <= hex1_sig;
    HEX2 <= hex2_sig;
	 
	 red<=red_signal;
	 green<=green_signal;






end architecture;
