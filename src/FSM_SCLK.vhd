library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
--use IEEE.MATH_REAL.all;

entity FSM_SCLK is -- architecture of FSM_SCLK
    generic (
        CPOL                :   boolean; --     := true;
        CPHA                :   boolean  --   := true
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
		en_SCLK			    :	IN	std_logic;
        tick                :   IN	std_logic;
        en_shift            :   OUT std_logic;
        en_sample           :   OUT std_logic;
		rst_n			    :	IN	std_logic; -- global reset 
		clk				    :	IN	std_logic -- global clock
	);
end entity;

architecture arch_FSM_SCLK of FSM_SCLK is

	-- #########################################################################################################################
	-- START SIGNAL
	-- #########################################################################################################################
	
	type status is (idle, wait_for_shift, shift_mode, wait_for_sampling, sampling_mode);
	signal s_reg, s_next: status;
		    
    -- #########################################################################################################################
	-- END SIGNAL
	-- ######################################################################################################################### 
	begin
			
		memory_status: process(clk) -- only clk sensivity (synchronous reset)
			begin
				if (rising_edge (clk)) then --rising edge detected
					if (rst_n = '0') then -- reset active low
						s_reg <= idle; --  register reset
					else 
						 s_reg <= s_next;
					end if;
				end if;
			end process;

		next_status_detect: process(en_SCLK, tick, s_reg) -- input RC to detect the next state
			begin
				s_next <= s_reg; -- to avoid inferred latches
				case s_reg is
					when idle => -- IDLE status
						if (en_SCLK = '0') then
							s_next <= idle;
						else
							if (CPHA = true) then
					            s_next <= wait_for_shift;
                            else -- on CPHA false the data in output must be available at the begin
                                s_next <= shift_mode;
                            end if;
						end if;
					when wait_for_shift => -- wait_for_shift status
						if (tick = '1') then
                            s_next <= shift_mode;
                        else
                            s_next <= wait_for_shift;
                        end if;
                    when shift_mode => -- shift_mode status
                        if (en_SCLK = '0' and CPHA = false) then 
                            s_next <= idle;
                        else 
                            s_next <= wait_for_sampling;
                        end if;
                    when wait_for_sampling => -- wait_for_sampling status
						if (tick = '1') then
                            s_next <= sampling_mode;
                        else
                            s_next <= wait_for_sampling;
                        end if;
                    when sampling_mode => -- sampling_mode status
                        if (en_SCLK = '0' and CPHA = true) then 
                            s_next <= idle;
                        else 
                            s_next <= wait_for_shift;
                        end if;
				end case;
			end process;	

		output_writing : process(s_reg) -- change the output at the change of the state (moore machine)
			begin
				case s_reg is
					when idle => -- IDLE status
						en_shift    <= '0';        
                        en_sample   <= '0';           
                    when wait_for_shift => -- wait_for_shift status
						en_shift    <= '0';        
                        en_sample   <= '0';
                    when shift_mode => -- shift_mode status
						en_shift    <= '1';        
                        en_sample   <= '0';
					when wait_for_sampling => -- wait_for_sampling status
						en_shift    <= '0';        
                        en_sample   <= '0';
                    when sampling_mode => -- sampling_mode status
						en_shift    <= '0';        
                        en_sample   <= '1';
				end case;
			end process;
	
end architecture;