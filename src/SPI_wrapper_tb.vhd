library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity SPI_wrapper_tb is
end SPI_wrapper_tb;

architecture beh of SPI_wrapper_tb is

    constant clk_period  : time := 25 ns; -- 40 MHz

    constant nbit_spi : integer := 8;
    constant CPOL : boolean := true;
    constant CPHA : boolean := true;

    component SPI_wrapper is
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
    end component;

    signal clk_TB      : std_logic := '0';
    signal rst_n_ext   : std_logic := '0';
    signal start_ext	: std_logic;		
    signal spi_busy_ext : std_logic;
    signal spi_done_ext : std_logic;
    signal SCLK_ext		: std_logic;		
    signal CS_n_ext		: std_logic;		
    signal MOSI_ext		: std_logic;		
    signal data_tx_ext		: std_logic_vector (nbit_spi - 1 downto 0);	
    signal data_rx_ext		: std_logic_vector (nbit_spi - 1 downto 0);		
    signal MISO_ext		: std_logic;	

    signal testing : boolean := true;

begin

    -- clock generator
    clk_TB <= not clk_TB after clk_period/2 when testing else '0';

    DUT : SPI_wrapper
        generic map (
            nbit_spi  => nbit_spi,
            CLK_FREQ  => 40_000_000,
            TICK_FREQ => 8_000_000,
            CPOL      => CPOL,
            CPHA      => CPHA
        )
        port map (
            start		=> start_ext,		
            spi_done	=> spi_done_ext,
            spi_busy	=> spi_busy_ext,
            SCLK		=> SCLK_ext,			
            CS_n		=> CS_n_ext,			
            MOSI		=> MOSI_ext,			
            MISO		=> MISO_ext,			
            data_tx		=> data_tx_ext,
            data_rx		=> data_rx_ext,
            rst_n		=> rst_n_ext,		
            clk 		=> clk_TB			
        );

    -- stimulus
    process
    begin

        rst_n_ext   <= '0';
        start_ext <= '0';

        wait for 500 ns;

        rst_n_ext <= '1';

        wait for 500 ns;

        start_ext <= '1';

        wait for 100 ns;

        start_ext <= '0';

        wait for 10 us;

        testing <= false;

        wait;
    end process;

end architecture;