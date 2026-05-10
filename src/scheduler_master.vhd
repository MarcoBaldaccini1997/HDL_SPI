library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_ARITH.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;
--use IEEE.MATH_REAL.all;

entity FSM_SPI_SCHEDULER_MASTER is -- architecture of FSM_SPI_SCHEDULER_MASTER
    generic (
        CPOL                :   boolean; --    := true;
        CPHA                :   boolean --    := true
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
end entity;

architecture arch_FSM_SPI_SCHEDULER_MASTER of FSM_SPI_SCHEDULER_MASTER is

	-- #########################################################################################################################
	-- START SIGNAL
	-- #########################################################################################################################
	
	type status is (idle, prepare_data, wait_for_shift, shift_mode, wait_for_sampling, sampling_mode, watch_for_end_word, prepare_next_word, wait_for_start_low);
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

		next_status_detect: process(start, en_sample, en_shift, init_done, word_end, multi_word, s_reg) -- input RC to detect the next state
			begin
				s_next <= s_reg; -- to avoid inferred latches
				case s_reg is
					when idle => -- IDLE status
						if (start = '0') then
							s_next <= idle;
						else
							s_next <= prepare_data;
						end if;
					when prepare_data => -- prepare_data status
						if (init_done = '0') then
							s_next <= prepare_data;
						else
						    if (CPHA = true) then
					            s_next <= wait_for_shift;
                            else
                                s_next <= wait_for_sampling;
                            end if;
						end if;
                    when wait_for_shift => -- wait_for_shift status
						if (en_shift = '0') then
							s_next <= wait_for_shift;
						else
							s_next <= shift_mode;
						end if;
                    when shift_mode => -- shift_mode status
						s_next <= wait_for_sampling;
                    when wait_for_sampling => -- wait_for_sampling status
						if (en_sample = '0') then
							s_next <= wait_for_sampling;
						else
							s_next <= sampling_mode;
						end if;
                     when sampling_mode => -- sampling_mode status
						s_next <= watch_for_end_word;
                    when watch_for_end_word => -- watch_for_end_word status
						if (word_end = '0') then
							s_next <= wait_for_shift;
						else
							if (multi_word = '0') then
						    	s_next <= wait_for_start_low;
						    else
						    	s_next <= prepare_next_word;
						    end if;
						end if;
                    when prepare_next_word => -- prepare_next_word status
						if (init_done = '0') then
							s_next <= prepare_next_word;
						else
						    s_next <= wait_for_shift;
						end if;
                    when wait_for_start_low => -- wait_for_start_low status
						if (start = '0') then
							s_next <= idle;
						else
							s_next <= wait_for_start_low;
						end if;
				end case;
			end process;	

		output_writing : process(s_reg) -- change the output at the change of the state (moore machine)
			begin 
				case s_reg is
					when idle => -- IDLE status
						end_transmisson     <= '0';
                        en_SCLK	            <= '0';
                        en_load             <= '0';
                        spi_busy            <= '0';
                        CS_n                <= '1';
                        en_cnt_word         <= '0';
					when prepare_data => -- prepare_data status
						end_transmisson     <= '0';
                        en_SCLK	            <= '0';
                        en_load             <= '1';
                        spi_busy            <= '1';
                        CS_n                <= '1';
                        en_cnt_word         <= '0';
                    when wait_for_shift => -- wait_for_shift status
						end_transmisson     <= '0';
                        en_SCLK	            <= '1';
                        en_load             <= '0';
                        spi_busy            <= '1';
                        CS_n                <= '0';
                        en_cnt_word         <= '0';
                    when shift_mode => -- shift_mode status
						end_transmisson     <= '0';
                        en_SCLK	            <= '1';
                        en_load             <= '0';
                        spi_busy            <= '1';
                        CS_n                <= '0';
                        en_cnt_word         <= '0';
                    when wait_for_sampling => -- wait_for_sampling status
						end_transmisson     <= '0';
                        en_SCLK	            <= '1';
                        en_load             <= '0';
                        spi_busy            <= '1';
                        CS_n                <= '0';
                        en_cnt_word         <= '0';
					when sampling_mode => -- sampling_mode status
						end_transmisson     <= '0';
                        en_SCLK	            <= '1';
                        en_load             <= '0';
                        spi_busy            <= '1';
                        CS_n                <= '0';
                        en_cnt_word         <= '1';
                    when watch_for_end_word => -- watch_for_end_word status
						end_transmisson     <= '0';
                        en_SCLK	            <= '1';
                        en_load             <= '0';
                        spi_busy            <= '1';
                        CS_n                <= '0';
                        en_cnt_word         <= '0';
                    when prepare_next_word => -- prepare_next_word status
						end_transmisson     <= '0';
                        en_SCLK	            <= '1';
                        en_load             <= '1';
                        spi_busy            <= '1';
                        CS_n                <= '0';
                        en_cnt_word         <= '0';
					when wait_for_start_low => -- wait_for_start_low status
						end_transmisson     <= '1';
                        en_SCLK	            <= '0';
                        en_load             <= '0';
                        spi_busy            <= '1';
                        CS_n                <= '1';
                        en_cnt_word         <= '0';
				end case;
			end process;
	
end architecture;