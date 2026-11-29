library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_counter30 is
end entity tb_counter30;

architecture sim of tb_counter30 is

    signal CLK100MHZ : std_logic := '0';
    signal SW        : std_logic_vector(15 downto 0) := (others => '0');
    signal LED       : std_logic_vector(15 downto 0);

    constant CLK_PERIOD : time := 10 ns;

begin

    uut: entity work.counter30_top
        port map (
            CLK100MHZ => CLK100MHZ,
            SW        => SW,
            LED       => LED
        );

    -- Klockgenerator
    clock_process: process
    begin
        while true loop
            CLK100MHZ <= '0';
            wait for CLK_PERIOD / 2;

            CLK100MHZ <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
    end process;

    -- Test av räknaren
    stimulus: process
    begin

        -- Räkna upp
        SW(0) <= '1';

        wait for CLK_PERIOD * 5;

        -- Byt till nedräkning
        SW(0) <= '0';

        wait for CLK_PERIOD * 5;

        -- Kontrollera att LED-utgångarna är definierade
        assert not is_x(LED(7 downto 0))
            report "LED innehåller okända värden!"
            severity error;

        report "Test completed successfully."
            severity note;

        wait;
    end process;

end architecture sim;
