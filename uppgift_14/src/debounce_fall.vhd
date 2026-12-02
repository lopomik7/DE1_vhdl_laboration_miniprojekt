-- Uppgift 14 -- Avstudsning (debounce_fall)
--
-- Synkroniserar en asynkron ingång (två flip-flop för att minska
-- metastabilitetsrisken) och filtrerar mekanisk studs. Ger en ren nivå
-- (clean) och en en-cykels tick (tick) när den filtrerade nivån går från 1
-- till 0 (fallande flank).
--
-- Parametern STABLE_CYCLES bestämmer avstudsningstiden. Med 100 MHz och
-- STABLE_CYCLES=1 000 000 blir filtertiden 10 ms.

library ieee;
use ieee.std_logic_1164.all;

entity debounce_fall is
  generic (STABLE_CYCLES : positive := 1000000);
  port (
    clk, reset : in std_logic;
    din        : in std_logic;
    clean      : out std_logic;
    tick       : out std_logic
  );
end entity;

architecture rtl of debounce_fall is
  signal sync1, sync2 : std_logic := '1';
  signal stable       : std_logic := '1';
  signal count        : natural range 0 to STABLE_CYCLES := 0;
  signal tick_reg     : std_logic := '0';
begin
  process(clk)
  begin
    if rising_edge(clk) then
      sync1 <= din;
      sync2 <= sync1;
      tick_reg <= '0';
      if reset = '1' then
        stable <= '1';
        count <= 0;
      elsif sync2 = stable then
        count <= 0;
      elsif count = STABLE_CYCLES-1 then
        stable <= sync2;
        count <= 0;
        if stable = '1' and sync2 = '0' then
          tick_reg <= '1';
        end if;
      else
        count <= count + 1;
      end if;
    end if;
  end process;
  clean <= stable;
  tick <= tick_reg;
end architecture;
