-- Omvandlar en BCD-siffra till rätt segmentmönster.
--
-- Segmentordningen är sseg(6 downto 0) = a,b,c,d,e,f,g.
library ieee;
use ieee.std_logic_1164.all;

entity bcd_to_sseg is
    port (
        bcd  : in  std_logic_vector(3 downto 0);
        sseg : out std_logic_vector(6 downto 0)
    );
end entity bcd_to_sseg;

architecture rtl of bcd_to_sseg is

begin

    process(bcd)
    begin
        case bcd is

            when "0000" => sseg <= "0000001";
            when "0001" => sseg <= "1001111";
            when "0010" => sseg <= "0010010";
            when "0011" => sseg <= "0000110";
            when "0100" => sseg <= "1001100";
            when "0101" => sseg <= "0100100";
            when "0110" => sseg <= "0100000";
            when "0111" => sseg <= "0001111";
            when "1000" => sseg <= "0000000";
            when "1001" => sseg <= "0000100";

            when others => sseg <= "1111111";

        end case;
    end process;

end architecture rtl;
