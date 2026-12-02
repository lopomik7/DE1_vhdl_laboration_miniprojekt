-- Miniprojekt -- Kodlås Deluxe
--
-- Fyra-sifrig kodlås implementerat med en synkron tillstådsmaskin (FSM)
-- beskriven med två processer: en klockad för tillståndsregistret och en
-- kombinatorisk för nästa-tillstånd-logiken.
--
-- Funktioner enligt PDF:ens miniprojekt:
--   * Låst == LD0 lyser, Öppet == LD1 lyser
--   * BTNL (W19) låser låset.
--   * En korrekt fyrsifrig sekvens öppna låset, en siffra i taget.
--   * Siffran 0-9 väljs med switcharna SW3..SW0 och registreras med BTNR (T17).
--   * Aktuell switchsiffra visas på högra sifran i 7-segmentsdisplayen.
--   * Kort glad ton vid korrekt kod, lägre sorgsen ton vid fel kod eller
--     när låset låses.


library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity code_lock is
  port (
    clk          : in  std_logic;
    btn_lock     : in  std_logic;
    btn_enter    : in  std_logic;
    sw           : in  std_logic_vector(3 downto 0);

    locked_led   : out std_logic;
    unlocked_led : out std_logic;

    an           : out std_logic_vector(3 downto 0);
    sseg         : out std_logic_vector(6 downto 0);

    buzz         : out std_logic
  );
end entity;

architecture rtl of code_lock is

  ------------------------------------------------------------------
  -- KOD
  ------------------------------------------------------------------

  constant CODE0 : unsigned(3 downto 0) := "0001";
  constant CODE1 : unsigned(3 downto 0) := "0011";
  constant CODE2 : unsigned(3 downto 0) := "0011";
  constant CODE3 : unsigned(3 downto 0) := "0111";

  ------------------------------------------------------------------
  -- AVSTUDSNING MED DEBOUNCE_FALL SOM SUBENHET
  -- 10 ms vid 100 MHz
  ------------------------------------------------------------------

  constant DB_CYCLES : positive := 1000000;

  signal l_n, e_n : std_logic;

  signal l_clean, e_clean : std_logic;

  signal l_press, e_press : std_logic;

  ------------------------------------------------------------------
  -- FSM
  ------------------------------------------------------------------

  type state_t is (
    LOCKED_0,
    DIGIT_1,
    DIGIT_2,
    DIGIT_3,
    OPEN_STATE
  );

  signal state_reg  : state_t := LOCKED_0;
  signal state_next : state_t := LOCKED_0;

  ------------------------------------------------------------------
  -- LJUD
  ------------------------------------------------------------------

  constant TONE_CYCLES : natural := 10_000_000;

  constant HAPPY_DIV : natural := 45_454;
  constant SAD_DIV   : natural := 90_908;

  signal tone_half_period :
    natural range 1 to SAD_DIV := HAPPY_DIV;

  signal tone_div_count :
    natural range 0 to SAD_DIV-1 := 0;

  signal tone_duration :
    natural range 0 to TONE_CYCLES-1 := 0;

  signal tone_active : std_logic := '0';
  signal buzz_reg    : std_logic := '0';

  signal happy_event : std_logic := '0';
  signal sad_event   : std_logic := '0';

begin

  ------------------------------------------------------------------
  -- 1. AVSTUDSNING AV KNAPPAR
  ------------------------------------------------------------------

  -- Knapparna är aktiva höga.
  -- Invertering gör att knapptryckning blir en fallande flank.

  l_n <= not btn_lock;
  e_n <= not btn_enter;

  -- Avstudsning av BTNL

  db_lock: entity work.debounce_fall
    generic map (
      STABLE_CYCLES => DB_CYCLES
    )
    port map (
      clk   => clk,
      reset => '0',
      din   => l_n,
      clean => l_clean,
      tick  => l_press
    );

  -- Avstudsning av BTNR

  db_enter: entity work.debounce_fall
    generic map (
      STABLE_CYCLES => DB_CYCLES
    )
    port map (
      clk   => clk,
      reset => '0',
      din   => e_n,
      clean => e_clean,
      tick  => e_press
    );


  ------------------------------------------------------------------
  -- 2. FSM: TILLSTÅNDSREGISTER
  ------------------------------------------------------------------

  process(clk)
  begin
    if rising_edge(clk) then
      state_reg <= state_next;
    end if;
  end process;


  ------------------------------------------------------------------
  -- 3. FSM: NÄSTA-TILLSTÅNDSLOGIK
  ------------------------------------------------------------------

  process(all)
  begin

    state_next <= state_reg;

    happy_event <= '0';
    sad_event   <= '0';

    -- Lås alltid låset med BTNL

    if l_press = '1' then

      state_next <= LOCKED_0;
      sad_event <= '1';

    else

      case state_reg is

        when LOCKED_0 =>

          if e_press = '1' then

            if unsigned(sw) = CODE0 then
              state_next <= DIGIT_1;
            else
              state_next <= LOCKED_0;
              sad_event <= '1';
            end if;

          end if;


        when DIGIT_1 =>

          if e_press = '1' then

            if unsigned(sw) = CODE1 then
              state_next <= DIGIT_2;
            else
              state_next <= LOCKED_0;
              sad_event <= '1';
            end if;

          end if;


        when DIGIT_2 =>

          if e_press = '1' then

            if unsigned(sw) = CODE2 then
              state_next <= DIGIT_3;
            else
              state_next <= LOCKED_0;
              sad_event <= '1';
            end if;

          end if;


        when DIGIT_3 =>

          if e_press = '1' then

            if unsigned(sw) = CODE3 then
              state_next <= OPEN_STATE;
              happy_event <= '1';
            else
              state_next <= LOCKED_0;
              sad_event <= '1';
            end if;

          end if;


        when OPEN_STATE =>

          state_next <= OPEN_STATE;

      end case;

    end if;

  end process;


  ------------------------------------------------------------------
  -- 4. LED-INDIKERING
  ------------------------------------------------------------------

  locked_led <= '1' when state_reg /= OPEN_STATE else '0';

  unlocked_led <= '1' when state_reg = OPEN_STATE else '0';


  ------------------------------------------------------------------
  -- 5. LJUDGENERATOR
  ------------------------------------------------------------------

  process(clk)
  begin
    if rising_edge(clk) then

      if happy_event = '1' or sad_event = '1' then

        if happy_event = '1' then
          tone_half_period <= HAPPY_DIV;
        else
          tone_half_period <= SAD_DIV;
        end if;

        tone_active <= '1';
        tone_duration <= 0;
        tone_div_count <= 0;
        buzz_reg <= '0';

      elsif tone_active = '1' then

        if tone_duration = TONE_CYCLES-1 then

          tone_active <= '0';
          tone_duration <= 0;
          buzz_reg <= '0';

        else

          tone_duration <= tone_duration + 1;

        end if;

        if tone_div_count = tone_half_period-1 then

          tone_div_count <= 0;
          buzz_reg <= not buzz_reg;

        else

          tone_div_count <= tone_div_count + 1;

        end if;

      else

        buzz_reg <= '0';
        tone_div_count <= 0;

      end if;

    end if;
  end process;

  buzz <= buzz_reg;


  ------------------------------------------------------------------
  -- 6. 7-SEGMENTSDISPLAY
  ------------------------------------------------------------------

  an <= "1110";

  process(sw)
  begin

    case sw is

      when "0000" => sseg <= "1000000"; -- 0
      when "0001" => sseg <= "1111001"; -- 1
      when "0010" => sseg <= "0100100"; -- 2
      when "0011" => sseg <= "0110000"; -- 3
      when "0100" => sseg <= "0011001"; -- 4
      when "0101" => sseg <= "0010010"; -- 5
      when "0110" => sseg <= "0000010"; -- 6
      when "0111" => sseg <= "1111000"; -- 7
      when "1000" => sseg <= "0000000"; -- 8
      when "1001" => sseg <= "0010000"; -- 9

      when others => sseg <= "1111111";

    end case;

  end process;

end architecture;
