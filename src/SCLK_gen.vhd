library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity SCLK_gen is
	generic (
        CLK_FREQ    : integer; -- := 40 * 1000 * 1000; -- replace with your clock (in Hz)
        TICK_FREQ   : integer; -- := 16 * 1000 * 1000; -- freq SCLK*2
        CPOL        : boolean; -- := true;
        CPHA        : boolean -- := true
        --  SPI MODE (MSB first)
        --  -------------------------------------
        --  |   MODE    |   CPOL    |   CPHA    |
        --  -------------------------------------
        --  |     0     |   false   |   false   |
        --  -------------------------------------
        --  |     1     |   false   |   true    |
        --  -------------------------------------
        --  |     2     |   true    |   false   |
        --  -------------------------------------
        --  |     3     |   true    |   true    |
        --  -------------------------------------
	);
	port (
        en_SCLK     : IN  std_logic;
        SCLK        : OUT std_logic;
        en_sample   : OUT std_logic;
        en_shift    : OUT std_logic;
        rst_n       : IN  std_logic; -- global reset 
		clk	        : IN  std_logic -- global clock
	);
end entity;

architecture arch_SCLK_gen of SCLK_gen is

	-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
	-- START EXTERNAL MODULES
	-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
				
	component tick_divider is
		generic (
			CLK_FREQ  : integer; -- main clock frequency (Hz)
            TICK_FREQ : integer  -- SCLK frequency * 2
		);
		port (
			en_tick : IN  std_logic;
            tick    : OUT std_logic;
            rst_n   : IN  std_logic;
		    clk	    : IN  std_logic
		);
	end component;

    component FSM_SCLK is
		generic (
            CPOL                :   boolean; --     := true;
            CPHA                :   boolean  --   := true
        );
	    port (
	    	en_SCLK			    :	IN	std_logic;
            tick       :   IN	std_logic;
            en_shift            :   OUT std_logic;
            en_sample           :   OUT std_logic;
	    	rst_n			    :	IN	std_logic; -- global reset 
	    	clk				    :	IN	std_logic -- global clock
	    );
	end component;
	
	-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
	-- END EXTERNAL MODULES
	-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@


	-- #########################################################################################################################
	-- START SIGNALS
	-- #########################################################################################################################
	
	signal internal_SCLK     : std_logic := '0'; -- SPI clock output
    signal internal_tick     : std_logic;        -- tick from divider
    signal internal_en_tick  : std_logic;        -- enable for divider

    signal internal_en_shift : std_logic;
    signal internal_en_sample : std_logic;
	    
    -- #########################################################################################################################
	-- END SIGNALS
	-- #########################################################################################################################

begin
								
	-- Tick divider instance (generates SCLK toggling event)
	i_FSM_SCLK : FSM_SCLK
		generic map (
			CPOL => CPOL,
            CPHA => CPHA
		)
        port map (
			en_SCLK => en_SCLK,
            tick => internal_tick,
            en_shift => internal_en_shift,
            en_sample => internal_en_sample,
            rst_n => rst_n,
            clk => clk
		);  

    i_tick_divider : tick_divider
		generic map (
			CLK_FREQ  => CLK_FREQ,
            TICK_FREQ => TICK_FREQ
		)
		port map (
			en_tick => internal_en_tick,
            tick    => internal_tick,   
            rst_n   => rst_n,   
            clk	    => clk   
		);  

    -- #########################################################################################################################
    -- SCLK generation process
    -- #########################################################################################################################
        
    seq_process: process(clk)

    begin

        if rising_edge(clk) then

            if rst_n = '0' then -- RESET active low
                internal_en_tick    <= '0';
                if (CPOL = true) then -- CPOL defines idle clock level
                    internal_SCLK <= '1';
                else
                    internal_SCLK <= '0';
                end if;
            else
                if (en_SCLK = '1') then -- enable SPI clock generation
                    internal_en_tick <= '1';
                    if internal_tick = '1' then -- tick from divider: defines SCLK edge
                        internal_SCLK <= not internal_SCLK; -- toggle SPI clock
                    end if;
                else -- disable SPI clock generation
                    internal_en_tick <= '0';
                    if CPOL = true then -- force idle state depending on CPOL
                        internal_SCLK <= '1';
                    else
                        internal_SCLK <= '0';
                    end if;

                end if;

            end if;

        end if;
    end process;
    
    SCLK <= internal_SCLK;
    en_sample <= internal_en_sample;
    en_shift <= internal_en_shift;
	
end architecture;