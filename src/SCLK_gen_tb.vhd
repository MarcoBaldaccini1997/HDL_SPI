library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity SCLK_gen_tb is
end SCLK_gen_tb;

architecture beh of SCLK_gen_tb is

    constant clk_period  : time := 25 ns; -- 40 MHz

    constant CPOL : boolean := true;
    constant CPHA : boolean := true;

    component SCLK_gen
        generic (
            CLK_FREQ  : integer;
            TICK_FREQ : integer;
            CPOL      : boolean;
            CPHA      : boolean
        );
        port (
            en_SCLK : in  std_logic;
            SCLK    : out std_logic;
            en_shift            :   OUT std_logic;
            en_sample           :   OUT std_logic;
            rst_n   : in  std_logic;
            clk     : in  std_logic
        );
    end component;

    signal clk_TB      : std_logic := '0';
    signal rst_n_ext   : std_logic := '0';
    signal en_SCLK_ext : std_logic := '0';
    signal SCLK_ext    : std_logic;
    signal en_shift_ext    : std_logic;
    signal en_sample_ext    : std_logic;

    signal testing : boolean := true;

begin

    -- clock generator
    clk_TB <= not clk_TB after clk_period/2 when testing else '0';

    DUT : SCLK_gen
        generic map (
            CLK_FREQ  => 40_000_000,
            TICK_FREQ => 8_000_000,
            CPOL      => CPOL,
            CPHA      => CPHA
        )
        port map (
            en_SCLK => en_SCLK_ext,
            SCLK    => SCLK_ext,
            en_shift    => en_shift_ext,
            en_sample    => en_sample_ext,
            rst_n   => rst_n_ext,
            clk     => clk_TB
        );

    -- stimulus
    process
    begin

        rst_n_ext   <= '0';
        en_SCLK_ext <= '0';

        wait for 500 ns;

        rst_n_ext <= '1';

        wait for 500 ns;

        en_SCLK_ext <= '1';

        wait for 10 us;

        testing <= false;

        wait;
    end process;

end architecture;