-- Debounce-kretsen väntar tills en knappsignal varit stabil tillräckligt länge
-- innan den godkänner knapptrycket. Det förhindrar att ett knapptryck registreras
-- flera gånger. Den fungerar med en tillståndsmaskin med fyra tillstånd och en
-- räknare. När knappen trycks ned går kretsen från zero till wait1.
--
-- Räknaren börjar räkna ned. Om knappen fortfarande är nedtryckt fortsätter
-- nedräkningen.
--
-- Om knappen släpps under tiden avbryts kontrollen och kretsen går tillbaka till
-- zero.
--
-- När räknaren når 1 går kretsen till one och skickar en puls på db_tick.
--
-- När knappen släpps går kretsen till wait0, där samma kontroll görs igen innan
-- den återgår till zero.
--
-- db_level: Visar om knappen är stabilt nedtryckt.
--
-- db_tick: Skickar en kort puls när ett knapptryck har godkänts. N bestämmer
-- räknarens storlek och därmed hur länge signalen måste vara stabil.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity debounce is
    generic (
        N : integer := 21
    );
    port (
        clk      : in  std_logic;
        reset    : in  std_logic;
        sw       : in  std_logic;
        db_level : out std_logic;
        db_tick  : out std_logic
    );
end debounce;

architecture fsmd of debounce is

    type state_type is (zero, wait1, one, wait0);

    signal state_reg, state_next : state_type;

    signal q_reg, q_next : unsigned(N-1 downto 0);

begin

    ------------------------------------------------
    -- REGISTER
    ------------------------------------------------

    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                state_reg <= zero;
                q_reg <= (others => '0');

            else
                state_reg <= state_next;
                q_reg <= q_next;

            end if;

        end if;
    end process;


    ------------------------------------------------
    -- NEXT STATE LOGIC
    ------------------------------------------------

    process(state_reg, q_reg, sw)
    begin

        state_next <= state_reg;
        q_next <= q_reg;

        db_level <= '0';
        db_tick <= '0';

        case state_reg is

            when zero =>

                db_level <= '0';

                if sw = '1' then
                    state_next <= wait1;
                    q_next <= (others => '1');
                end if;


            when wait1 =>

                db_level <= '0';

                if sw = '1' then

                    if q_reg = 1 then
                        state_next <= one;
                        q_next <= (others => '0');
                        db_tick <= '1';

                    else
                        q_next <= q_reg - 1;
                    end if;

                else
                    state_next <= zero;
                    q_next <= (others => '0');
                end if;


            when one =>

                db_level <= '1';

                if sw = '0' then
                    state_next <= wait0;
                    q_next <= (others => '1');
                end if;


            when wait0 =>

                db_level <= '1';

                if sw = '0' then

                    if q_reg = 1 then
                        state_next <= zero;
                        q_next <= (others => '0');

                    else
                        q_next <= q_reg - 1;
                    end if;

                else
                    state_next <= one;
                    q_next <= (others => '0');
                end if;

        end case;

    end process;

end fsmd;
