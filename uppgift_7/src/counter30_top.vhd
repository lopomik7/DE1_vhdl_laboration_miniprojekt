library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter30_top is
    port (
        CLK100MHZ : in  std_logic;
        SW        : in  std_logic_vector(15 downto 0);
        LED       : out std_logic_vector(15 downto 0)
    );
end entity counter30_top;

architecture rtl of counter30_top is

    signal counter : unsigned(29 downto 0) := (others => '0');

begin

    process (CLK100MHZ)
    begin
        if rising_edge(CLK100MHZ) then

            if SW(0) = '1' then
                counter <= counter + 1;
            else
                counter <= counter - 1;
            end if;

        end if;
    end process;

    -- Visa de åtta mest signifikanta bitarna på LED7..LED0.
    LED(7 downto 0) <= std_logic_vector(counter(29 downto 22));

    -- Övriga lysdioder släcks.
    LED(15 downto 8) <= (others => '0');

end architecture rtl;
