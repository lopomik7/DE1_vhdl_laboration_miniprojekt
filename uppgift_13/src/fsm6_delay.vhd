library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Entity beskriver modulens namn, parametrar och in-/utgångar.
entity fsm6_delay is

  -- DELAY_CYCLES bestämmer hur många klockcykler
  -- varje tillstånd ska vara aktivt.
  -- Standardvärdet är 2000 klockcykler.
  generic (DELAY_CYCLES : positive := 2000);

  port (
    clk, reset, go : in std_logic; -- Ingångar
    z              : out std_logic -- Utgång
  );

end entity;


architecture rtl of fsm6_delay is

  -- Definierar de sex olika tillstånden i tillståndsmaskinen.
  type state_t is (one, two, three, four, five, six);

  -- state_reg innehåller det aktuella tillståndet.
  -- state_next innehåller nästa tillstånd.
  signal state_reg, state_next : state_t := one;

  -- Räknare som räknar antalet klockcykler under fördröjningen.
  -- Räknar från 0 till DELAY_CYCLES-1.
  signal delay_count : natural range 0 to DELAY_CYCLES-1 := 0;

  -- Visar om fördröjningen är aktiv.
  -- '0' = ingen fördröjning pågår.
  -- '1' = fördröjning pågår.
  signal wait_active : std_logic := '0';


begin

  -- Process 1: Hanterar tillståndsregistret och räknaren.
  -- Processen körs vid varje stigande klockflank.
  process(clk)
  begin
    if rising_edge(clk) then

      -- Reset återställer tillståndsmaskinen och räknaren.
      if reset = '1' then
        state_reg <= one;
        delay_count <= 0;
        wait_active <= '0';

      -- Om maskinen är i tillstånd one och ingen
      -- fördröjning pågår kan den ta emot en startsignal.
      elsif state_reg = one and wait_active = '0' then

        -- När go blir hög startas fördröjningen.
        if go = '1' then
          wait_active <= '1';
          delay_count <= 0;
        end if;

      -- När räknaren nått det inställda antalet cykler
      -- är fördröjningen färdig.
      elsif delay_count = DELAY_CYCLES-1 then

        -- Nollställ räknaren.
        delay_count <= 0;

        -- Avsluta fördröjningen.
        wait_active <= '0';

        -- Gå vidare till nästa tillstånd.
        state_reg <= state_next;

      else

        -- Öka räknaren med ett för varje klockcykel.
        delay_count <= delay_count + 1;

      end if;
    end if;
  end process;


  -- Process 2: Bestämmer vilket tillstånd som kommer härnäst.
  -- Denna process är kombinatorisk och reagerar på
  -- förändringar i det aktuella tillståndet.
  process(state_reg)
  begin
    case state_reg is

      when one   => state_next <= two;
      when two   => state_next <= three;
      when three => state_next <= four;
      when four  => state_next <= five;
      when five  => state_next <= six;
      when six   => state_next <= one;

    end case;
  end process;


  -- Process 3: Bestämmer utgången z beroende på aktuellt tillstånd.
  -- Detta är en kombinatorisk tilldelning.
  with state_reg select
    z <= '0' when one,    -- Tillstånd one ger z = 0
         '1' when two,    -- Tillstånd two ger z = 1
         '1' when three,  -- Tillstånd three ger z = 1
         '0' when four,   -- Tillstånd four ger z = 0
         '1' when five,   -- Tillstånd five ger z = 1
         '0' when six;    -- Tillstånd six ger z = 0

end architecture;
