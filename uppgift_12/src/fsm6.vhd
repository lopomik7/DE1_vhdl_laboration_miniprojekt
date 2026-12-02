library ieee;
use ieee.std_logic_1164.all;

-- Entity beskriver tillståndsmaskinens namn
-- samt vilka signaler som används som in- och utgångar.
entity fsm6 is
  port (
    clk, reset, go : in std_logic; -- Ingångssignaler
    z              : out std_logic -- Utsignal
  );
end entity;


architecture rtl of fsm6 is

  -- Skapar sex olika tillstånd som tillståndsmaskinen
  -- kan befinna sig i.
  type state_t is (one, two, three, four, five, six);

  -- state_reg lagrar det aktuella tillståndet.
  -- state_next anger vilket tillstånd som kommer härnäst.
  -- Tillståndsmaskinen startar i tillstånd one.
  signal state_reg, state_next : state_t := one;


begin

  -- PROCESS 1: Tillståndsregister
  -- Uppdaterar det aktuella tillståndet vid varje
  -- stigande klockflank.
  process(clk)
  begin
    if rising_edge(clk) then

      -- Om reset är hög återställs tillståndsmaskinen
      -- till starttillståndet one.
      if reset = '1' then
        state_reg <= one;

      -- Om reset inte är aktivt går maskinen vidare
      -- till det tillstånd som state_next anger.
      else
        state_reg <= state_next;
      end if;

    end if;
  end process;


  -- PROCESS 2: Tillståndslogik
  -- Bestämmer vilket tillstånd som ska komma härnäst.
  -- Processen reagerar på förändringar i state_reg och go.
  process(state_reg, go)
  begin

    -- Standardvärdet är att stanna kvar i det aktuella
    -- tillståndet om inget annat anges.
    state_next <= state_reg;

    case state_reg is

      -- Tillstånd one:
      -- Maskinen väntar på att go ska bli hög.
      -- När go = 1 går maskinen vidare till two.
      when one =>
        if go = '1' then
          state_next <= two;
        end if;

      -- Tillstånd two går automatiskt vidare till three.
      when two =>
        state_next <= three;

      -- Tillstånd three går vidare till four.
      when three =>
        state_next <= four;

      -- Tillstånd four går vidare till five.
      when four =>
        state_next <= five;

      -- Tillstånd five går vidare till six.
      when five =>
        state_next <= six;

      -- Tillstånd six går tillbaka till one.
      -- Därefter väntar maskinen på en ny go-signal.
      when six =>
        state_next <= one;

    end case;
  end process;


  -- PROCESS 3: Utgångslogik
  -- Bestämmer värdet på z beroende på vilket
  -- tillstånd tillståndsmaskinen befinner sig i.
  with state_reg select

    z <= '0' when one,    -- Tillstånd one ger z = 0
         '1' when two,    -- Tillstånd two ger z = 1
         '1' when three,  -- Tillstånd three ger z = 1
         '0' when four,   -- Tillstånd four ger z = 0
         '1' when five,   -- Tillstånd five ger z = 1
         '0' when six;    -- Tillstånd six ger z = 0

end architecture;
