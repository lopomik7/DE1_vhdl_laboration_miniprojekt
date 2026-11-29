-- Multiplexern använder en frekvensdelare.
--
--     Klockfrekvens: 100 MHz.
--
--     Räknaren växlar display var 100 000:e klockcykel.
--
--     Växlingsfrekvens: 1 kHz.
--
--     Varje display uppdateras ungefär 333 gånger per sekund.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mux_31 is
    generic (
        DIVISOR : positive := 100000
    );
    port (
        clk    : in  std_logic;
        bcd0   : in  std_logic_vector(3 downto 0);
        bcd1   : in  std_logic_vector(3 downto 0);
        bcd2   : in  std_logic_vector(3 downto 0);
        bcd_out : out std_logic_vector(3 downto 0);
        sel    : out std_logic_vector(1 downto 0)
    );
end entity mux_31;

architecture rtl of mux_31 is

    signal divider : integer range 0 to DIVISOR - 1 := 0;
    signal select_reg : unsigned(1 downto 0) := "00";

begin

    process(clk)
    begin
        if rising_edge(clk) then

            if divider = DIVISOR - 1 then
                divider <= 0;

                if select_reg = "10" then
                    select_reg <= "00";
                else
                    select_reg <= select_reg + 1;
                end if;

            else
                divider <= divider + 1;
            end if;

        end if;
    end process;

    process(select_reg, bcd0, bcd1, bcd2)
    begin
        case select_reg is

            when "00" =>
                bcd_out <= bcd0;

            when "01" =>
                bcd_out <= bcd1;

            when "10" =>
                bcd_out <= bcd2;

            when others =>
                bcd_out <= "0000";

        end case;
    end process;

    sel <= std_logic_vector(select_reg);

end architecture rtl;
