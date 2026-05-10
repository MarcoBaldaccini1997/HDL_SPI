library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
--use IEEE.math_real.all;

entity SIPO_SHIFT_REGISTER is --  SIPO_SHIFT_REGISTER
  generic ( 
    n_bit_register : positive --:= 16 
  );
  port (
	en_shift			:	IN	std_logic;
    serial_input		:	IN	std_logic;
	parallel_output	    :	OUT std_logic_vector (n_bit_register - 1 downto 0);
	rst_n 				:	IN	std_logic; -- global reset 
	clk 				:	IN	std_logic -- global clock
  );
end entity;

architecture arch_SIPO_SHIFT_REGISTER of SIPO_SHIFT_REGISTER is
		
	signal out_reg_pre_clk : std_logic_vector (n_bit_register - 1 downto 0) := (others => '0');
	signal out_reg_post_clk : std_logic_vector (n_bit_register - 1 downto 0) := (others => '0'); 
		
	begin
		
		comb_process: process(clk)
			begin
				if (rising_edge (clk)) then -- rising edge detected
					if (rst_n = '0') then -- reset active low
						out_reg_pre_clk <= (others => '0'); -- register reset
					else 
						if (en_shift = '1') then
							out_reg_pre_clk (n_bit_register - 1 downto 0) <= out_reg_post_clk (n_bit_register - 2 downto 0) & serial_input;
						end if;
					end if;
				end if;
			end process;
		
		out_reg_post_clk <= out_reg_pre_clk;
		parallel_output <= out_reg_post_clk;
				
end architecture;