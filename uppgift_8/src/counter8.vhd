library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter8 is
    port (
        CLK100MHZ : in  std_logic;
        SW        : in  std_logic;
        LED       : out std_logic_vector(7 downto 0)
    );
end entity counter8;

architecture rtl of counter8 is

    signal counter : unsigned(7 downto 0) := (others => '0');

begin

    process (CLK100MHZ)
    begin
        if rising_edge(CLK100MHZ) then

            if SW = '1' then
                counter <= counter + 1;
            else
                counter <= counter - 1;
            end if;

        end if;
    end process;

    LED <= std_logic_vector(counter);

end architecture rtl;
