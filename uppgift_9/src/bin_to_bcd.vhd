-- 8-bit binary to bcd converter
-- Based on code by LBEbooks

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bin_to_bcd is
	port(
		bin: in unsigned (7 downto 0);
      bcd0: out unsigned (3 downto 0);
		bcd1: out unsigned (3 downto 0);
		bcd2: out unsigned (3 downto 0)
	);
end bin_to_bcd;

architecture arch of bin_to_bcd is

	signal P : unsigned (9 downto 0) := (others => '0');

begin

	process(bin)

	variable z: unsigned (17 downto 0);

	begin
		for i in 0 to 17 loop
			z(i) := '0';
    	end loop;
 		z(10 downto 3) := bin;
 
    	for i in 0 to 4 loop
			if z(11 downto 8) > 4 then
		   	z(11 downto 8) := z(11 downto 8) + 3;
			end if;
			if z(15 downto 12) > 4 then
		   	z(15 downto 12) := z(15 downto 12) + 3;
			end if;
			z(17 downto 1) := z(16 downto 0);
    	end loop;

	P <= z(17 downto 8);
	end process;

	bcd0 <= P(3 downto 0);
	bcd1 <= P(7 downto 4);
	bcd2 <= "00" & P(9 downto 8);

end arch;
