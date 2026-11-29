-- Denna dekoder styr vilken display som aktiveras.
--
-- Basys3 använder aktivt låga anodsignaler, vilket betyder att 0 aktiverar displayen.
library ieee;
use ieee.std_logic_1164.all;

entity dec_24 is
    port (
        sel : in  std_logic_vector(1 downto 0);
        an  : out std_logic_vector(3 downto 0)
    );
end entity dec_24;

architecture rtl of dec_24 is

begin

    process(sel)
    begin
        case sel is

            when "00" =>
                an <= "1110";

            when "01" =>
                an <= "1101";

            when "10" =>
                an <= "1011";

            when others =>
                an <= "1111";

        end case;
    end process;

end architecture rtl;
