library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity SPI_wrapper is
	generic (
		nbit_spi    : integer; -- := 8;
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
	port ( -- definisco le porte di ingresso e di uscita
		start							:	IN	std_logic;
		spi_done						:	OUT	std_logic;
        spi_busy						:	OUT	std_logic;
		SCLK							:	OUT	std_logic;
		CS_n							:	OUT	std_logic;
		MOSI							:	OUT	std_logic;
		MISO							:	IN	std_logic;
		data_tx							:	IN	std_logic_vector (nbit_spi - 1 downto 0);
		data_rx							:	OUT	std_logic_vector (nbit_spi - 1 downto 0);
		rst_n							:	IN	std_logic; -- global reset 
		clk 							:	IN	std_logic -- global clock
	);
end entity;

architecture arch_SPI_wrapper of SPI_wrapper is

				
	
	-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
	-- START MODULES
	-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
	
    component FSM_SPI_SCHEDULER_MASTER is -- architecture of FSM_SPI_SCHEDULER_MASTER
        generic (
            CPOL                :   boolean; --    := true;
            CPHA                :   boolean --    := true
        );
    	port (
    		start			    :	IN	std_logic;
            init_done           :   IN  std_logic;
            en_sample           :   IN	std_logic;
            en_shift            :   IN	std_logic;
            word_end            :   IN	std_logic;
            multi_word          :   IN	std_logic;
            CS_n                :   OUT	std_logic;
    		end_transmisson	    :	OUT	std_logic;
            en_SCLK	            :	OUT	std_logic;
            en_load     	    :	OUT	std_logic;
            en_cnt_word   	    :	OUT	std_logic;
            spi_busy            :   OUT std_logic;
    		rst_n			    :	IN	std_logic; -- global reset 
    		clk				    :	IN	std_logic -- global clock
    	);
    end component;

    component SCLK_gen is
    	generic (
            CLK_FREQ    : integer; -- := 40 * 1000 * 1000; -- replace with your clock (in Hz)
            TICK_FREQ   : integer; -- := 16 * 1000 * 1000; -- freq SCLK*2
            CPOL        : boolean; -- := true;
            CPHA        : boolean -- := true
    	);
    	port (
            en_SCLK     : IN  std_logic;
            SCLK        : OUT std_logic;
            en_sample   : OUT std_logic;
            en_shift    : OUT std_logic;
            rst_n       : IN  std_logic; -- global reset 
    		clk	        : IN  std_logic -- global clock
    	);
    end component;

    component cnt_word is
        generic(
            WORD_WIDTH : integer
        );
        port(
            en_load     : IN    std_logic;
            en_cnt_word : IN    std_logic;
            word_end    : OUT   std_logic;
            rst_n       : IN    std_logic; -- global reset 
            clk         : IN    std_logic -- global clock
        );
    end component;
					
	-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
	-- END MODULES
	-- @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@



	-- #########################################################################################################################
	-- START SIGNAL
	-- #########################################################################################################################
	
	signal tmp_tx : std_logic_vector (nbit_spi - 1 downto 0);
	signal tmp_rx : std_logic_vector (nbit_spi - 1 downto 0);
	signal MISO_MOSI : std_logic;
    signal internal_mosi : std_logic;
    signal internal_miso : std_logic;
    signal internal_sclk : std_logic;
    signal internal_cs_n : std_logic;
    signal internal_init_done : std_logic;

    signal internal_spi_busy : std_logic;
    signal internal_en_cnt_word : std_logic;
    signal internal_en_load : std_logic;
    signal internal_en_SCLK : std_logic;
    signal internal_end_transmisson : std_logic;
    signal internal_en_sample : std_logic;
    signal internal_en_shift  : std_logic;
    signal internal_word_end  : std_logic;
    signal internal_multi_word : std_logic;
	    
    -- #########################################################################################################################
	-- END SIGNAL
	-- ######################################################################################################################### 
	begin
				
        internal_init_done <= '1'; -- tmp
        internal_multi_word <= '0'; -- tmp
				
		i_FSM_SPI_SCHEDULER_MASTER : FSM_SPI_SCHEDULER_MASTER
			generic map (
                CPOL    => CPOL,
                CPHA    => CPHA
			)
			port map (
				start			    => start,        
                init_done           => internal_init_done,
                en_sample           => internal_en_sample,
                en_shift            => internal_en_shift,
                word_end            => internal_word_end,
                multi_word          => internal_multi_word,
                CS_n                => internal_cs_n,
                end_transmisson     => internal_end_transmisson,
                en_SCLK	            => internal_en_SCLK,
                en_load     	    => internal_en_load,      
                en_cnt_word   	    => internal_en_cnt_word,    
                spi_busy            => internal_spi_busy,
                rst_n			    => rst_n,        
                clk				    => clk       
			);  

        i_SCLK_gen : SCLK_gen
			generic map (
				CLK_FREQ    => CLK_FREQ,
                TICK_FREQ   => TICK_FREQ,
                CPOL        => CPOL,
                CPHA        => CPHA
			)
			port map (
				en_SCLK     => internal_en_SCLK,
                SCLK        => internal_sclk,
                en_sample   => internal_en_sample,
                en_shift    => internal_en_shift,
                rst_n       => rst_n,
                clk	        => clk    
			);  

        i_cnt_word : cnt_word
			generic map (
				WORD_WIDTH    => nbit_spi
			)
			port map (
				en_load     => internal_en_load,
                en_cnt_word => internal_en_cnt_word,
                word_end    => internal_word_end,
                rst_n       => rst_n,
                clk         => clk
			);  
		
    spi_done	<= internal_end_transmisson;
    spi_busy	<= internal_spi_busy;
    SCLK		<= internal_sclk;			
    CS_n		<= internal_cs_n;			
    MOSI		<= internal_mosi;			
    data_rx		<= tmp_rx;

end architecture;