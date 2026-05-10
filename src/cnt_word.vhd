library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use IEEE.MATH_REAL.ALL;

entity cnt_word is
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
end entity;

architecture rtl of cnt_word is

    -- counter width derived from WORD_WIDTH
    constant COUNTER_WIDTH : natural := integer(ceil(log2(real(WORD_WIDTH))));

    signal counter     : unsigned(COUNTER_WIDTH-1 downto 0);
    signal word_end_i   : std_logic := '0';

begin

    seq_process: process(clk)
    begin
        if rising_edge(clk) then
            if rst_n = '0' then
                -- reset active low
                counter     <= (others => '0');
                word_end_i  <= '0';
            else
                if en_load = '1' then
                    -- counter reset
                    counter     <= to_unsigned(WORD_WIDTH - 1, counter'length);
                    word_end_i  <= '0';
                else
                    -- default value (important: 1-cycle pulse)
                    word_end_i <= '0';
                    if en_cnt_word = '1' then
                        if counter = 0 then
                            -- word finished
                            counter     <= to_unsigned(WORD_WIDTH - 1, counter'length);
                            word_end_i  <= '1';

                        else
                            -- normal decrement
                            counter <= counter - 1;
                        end if;

                    end if;
                end if;
            end if;
        end if;
    end process;

    -- output
    word_end <= word_end_i;

end architecture;