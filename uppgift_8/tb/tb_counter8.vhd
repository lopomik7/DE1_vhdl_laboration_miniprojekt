library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_counter8 is
end entity tb_counter8;

architecture sim of tb_counter8 is

    signal CLK100MHZ : std_logic := '0';
    signal SW        : std_logic := '1';
    signal LED       : std_logic_vector(7 downto 0);

    constant CLK_PERIOD : time := 10 ns;

begin

    -- Instans av räknaren
    uut: entity work.counter8
        port map (
            CLK100MHZ => CLK100MHZ,
            SW        => SW,
            LED       => LED
        );

    -- Klockgenerator: 100 MHz
    clock_process: process
    begin
        while true loop
            CLK100MHZ <= '0';
            wait for CLK_PERIOD / 2;

            CLK100MHZ <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
    end process;

    -- Teststimuli
    stimulus_process: process
    begin

        -- Räkna upp under 10 klockcykler
        SW <= '1';
        wait for CLK_PERIOD * 10;

        -- Räkna ner under 10 klockcykler
        SW <= '0';
        wait for CLK_PERIOD * 10;

        -- Räkna upp igen
        SW <= '1';
        wait for CLK_PERIOD * 5;

        -- Räkna ner igen
        SW <= '0';
        wait for CLK_PERIOD * 5;

        report "Simulation completed successfully."
            severity note;

        wait;
    end process;

end architecture sim;
