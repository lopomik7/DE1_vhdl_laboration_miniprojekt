-- 30-bitars räknare som räknar upp eller ner med 100 MHz.
--
-- SW0 styr räknariktningen.
--
-- U18 används som synkron reset.
--
-- De åtta mest signifikanta räknarbitarna (counter(29 downto 22)) omvandlas till tre BCD-siffror.
--
-- Tre av fyra displayer används för hundratal, tiotal och ental.
--
-- Multiplexningen sker genom en räknare som delar ned klockfrekvensen.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter is
    port (
        clk     : in  std_logic;
        switch  : in  std_logic;
        reset   : in  std_logic;
        count   : out std_logic_vector(29 downto 0)
    );
end entity counter;

architecture rtl of counter is

    signal counter_reg : unsigned(29 downto 0) := (others => '0');

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                counter_reg <= (others => '0');

            elsif switch = '1' then
                counter_reg <= counter_reg + 1;

            else
                counter_reg <= counter_reg - 1;

            end if;
        end if;
    end process;

    count <= std_logic_vector(counter_reg);

end architecture rtl;
