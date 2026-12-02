-- Uppgift 14 -- Kvadraturgivare och svepande LED-mönster
--
-- Läser av en mekanisk kvadraturgivare (encoder) med A/B och bestämmer
-- rotationsriktningen, och flyttar därefter ett 16-bitars one-hot-mönster
-- i den riktningen.
--
-- Förlitar sig på debounce_fall för synkronisering och avstudsning av A.
-- En fallande A-flank ger ett tick. På den rena A-flanken avläses B: hög
-- vänster, lägg höger.

library ieee;
use ieee.std_logic_1164.all;

entity encoder_led is
  generic (
    STABLE_CYCLES : positive := 1000000
  );
  port (
    clk, reset : in std_logic;
    enc_a, enc_b : in std_logic;
    LEDs : out std_logic_vector(15 downto 0)
  );
end entity;

architecture rtl of encoder_led is

  signal a_clean, a_tick : std_logic;

  signal b_sync1, b_sync2 : std_logic := '1';

  -- Börja med LD7 tänd
  signal pattern : std_logic_vector(15 downto 0) := x"0080";

begin

  -- Avstudsningskrets för signal A
  u_db: entity work.debounce_fall
    generic map (
      STABLE_CYCLES => STABLE_CYCLES
    )
    port map (
      clk   => clk,
      reset => reset,
      din   => enc_a,
      clean => a_clean,
      tick  => a_tick
    );

  -- Synkronisering av signal B
  process(clk)
  begin
    if rising_edge(clk) then
      b_sync1 <= enc_b;
      b_sync2 <= b_sync1;

      if reset = '1' then
        pattern <= x"0080";

      elsif a_tick = '1' then

        -- Bestäm rotationsriktning med hjälp av B
        if b_sync2 = '1' then

          -- Flytta LED-pricken åt vänster
          if pattern(15) = '0' then
            pattern <= pattern(14 downto 0) & '0';
          end if;

        else

          -- Flytta LED-pricken åt höger
          if pattern(0) = '0' then
            pattern <= '0' & pattern(15 downto 1);
          end if;

        end if;
      end if;
    end if;
  end process;

  LEDs <= pattern;

end architecture;
