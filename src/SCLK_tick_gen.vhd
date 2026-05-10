library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.MATH_REAL.ALL;

entity tick_divider is
    generic(
        CLK_FREQ    : integer; -- := 50 * 1000 * 1000; -- replace with your clock (in Hz)
        TICK_FREQ   : integer -- := 8 * 1000 * 1000      -- freq SCLK*2
    );
    port(
        en_tick : IN    std_logic;
        tick    : OUT   std_logic;
        rst_n   : IN    std_logic; -- global reset 
		clk	    : IN    std_logic -- global clock
    );
end entity;

architecture rtl of tick_divider is

    constant COUNT_MAX : integer := ((CLK_FREQ / TICK_FREQ) - 1);
    
    constant COUNTER_WIDTH : natural := integer (ceil (log2 (real (COUNT_MAX + 1))));

    signal counter : unsigned(COUNTER_WIDTH-1 downto 0) := (others => '0');
    signal tick_r  : std_logic := '0';

    begin

        seq_process: process(clk)
			begin
				if (rising_edge (clk)) then -- rising edge detected
					if (rst_n = '0') then -- reset active low
                        tick_r <= '0';
						counter <= (others => '0'); -- counter reset
					else 
						if (en_tick = '0') then
							tick_r <= '0';
						    counter <= (others => '0'); -- counter reset
                        else
                            if counter = to_unsigned (COUNT_MAX, counter'length) then
                                counter <= (others => '0');
                                tick_r  <= '1'; -- tick per 1 clock
                            else
                                counter <= counter + 1;
                                tick_r  <= '0';
                            end if; 
						end if;
					end if;
				end if;
			end process;

    tick <= tick_r;

end architecture;