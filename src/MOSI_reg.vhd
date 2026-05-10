library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
--use IEEE.math_real.all;

entity PISO_SHIFT_REGISTER is --  PISO_SHIFT_REGISTER
  generic ( 
    n_bit_register : positive --:= 16 
  );
  port (
    en_load			:	in	std_logic;
	en_shift		:	in  std_logic;
	parallel_input	:	in  std_logic_vector (n_bit_register - 1 downto 0);
	serial_output	:	out	std_logic;
	rst_n 			:	in	std_logic; -- global reset 
	clk 			:	in	std_logic -- global clock
  );
end entity;

architecture arch_PISO_SHIFT_REGISTER of PISO_SHIFT_REGISTER is
		
	signal out_reg_pre_clk : std_logic_vector (n_bit_register - 1 downto 0) := (others => '0'); 
	--signal out_reg_post_clk : std_logic_vector (n_bit_register - 1 downto 0) := (others => '0');
		
	begin
		
		comb_process: process(clk)
			begin
				if (rising_edge (clk)) then -- rising edge detected
					if (rst_n = '0') then -- reset active low
						out_reg_pre_clk <= (others => '0'); -- register reset
					else 
						if (en_load = '1') then
							out_reg_pre_clk <= parallel_input;
						elsif (en_shift = '1') then
							out_reg_pre_clk (n_bit_register - 1 downto 0) <= out_reg_pre_clk (n_bit_register - 2 downto 0) & '0';
						end if;
					end if;
				end if;
			end process;
		
		--out_reg_post_clk <= out_reg_pre_clk;
		serial_output <= out_reg_pre_clk (n_bit_register - 1);
				
end architecture;