-- Miniprojekt: Kodlas Deluxe
-- Basys3
--
-- Kod: 1-2-3-4
--
-- LD0: Låset ar låst
-- LD1: Låset ar öppet
-- BTNL: Lås låset
-- BTNR: Mata in vald siffra
-- SW3..SW0: Valj siffra 0-9
-- BTNC: Reset
--
-- FSM: Synkron tillstandsmaskin med tva processer.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity code_lock is
    generic (
        DEBOUNCE_N : integer := 21
    );

    port (
        clk     : in  std_logic;
        reset   : in  std_logic;

        btnl    : in  std_logic;
        btnr    : in  std_logic;

        sw      : in  std_logic_vector(3 downto 0);

        led     : out std_logic_vector(1 downto 0);

        seg     : out std_logic_vector(6 downto 0);
        an      : out std_logic_vector(3 downto 0);
        dp      : out std_logic;

        buzzer  : out std_logic
    );
end code_lock;


architecture Behavioral of code_lock is

    ------------------------------------------------
    -- FSM
    ------------------------------------------------

    type state_type is (
        LOCKED_0,
        LOCKED_1,
        LOCKED_2,
        LOCKED_3,
        UNLOCKED
    );

    signal state_reg, state_next : state_type;


    ------------------------------------------------
    -- DEBOUNCE
    ------------------------------------------------

    signal btnr_tick  : std_logic;
    signal btnl_tick  : std_logic;

    signal btnr_level : std_logic;
    signal btnl_level : std_logic;


    ------------------------------------------------
    -- SOUND
    ------------------------------------------------

    signal happy_start : std_logic;
    signal sad_start   : std_logic;

    signal buzzer_reg : std_logic := '0';

    signal tone_count :
        integer range 0 to 40000 := 0;

    signal sound_time :
        integer range 0 to 30000000 := 0;

    signal tone_half_period :
        integer range 1 to 40000 := 19000;


begin

    ------------------------------------------------
    -- DEBOUNCE BTNR
    ------------------------------------------------

    debounce_right : entity work.debounce
        generic map (
            N => DEBOUNCE_N
        )
        port map (
            clk      => clk,
            reset    => reset,
            sw       => btnr,
            db_level => btnr_level,
            db_tick  => btnr_tick
        );


    ------------------------------------------------
    -- DEBOUNCE BTNL
    ------------------------------------------------

    debounce_left : entity work.debounce
        generic map (
            N => DEBOUNCE_N
        )
        port map (
            clk      => clk,
            reset    => reset,
            sw       => btnl,
            db_level => btnl_level,
            db_tick  => btnl_tick
        );


    ------------------------------------------------
    -- PROCESS 1: FSM REGISTER
    -- Synkron process
    ------------------------------------------------

    process(clk)
    begin

        if rising_edge(clk) then

            if reset = '1' then
                state_reg <= LOCKED_0;

            else
                state_reg <= state_next;

            end if;

        end if;

    end process;


    ------------------------------------------------
    -- PROCESS 2: FSM NEXT STATE LOGIC
    -- Kombinatorisk process
    ------------------------------------------------

    process(state_reg, btnr_tick, btnl_tick, sw)
    begin

        -- Standardvarden
        state_next <= state_reg;

        happy_start <= '0';
        sad_start <= '0';


        -- BTNL laser alltid laset

        if btnl_tick = '1' then

            state_next <= LOCKED_0;
            sad_start <= '1';

        else

            case state_reg is

                ------------------------------------
                -- SIFFRA 1
                ------------------------------------

                when LOCKED_0 =>

                    if btnr_tick = '1' then

                        if sw = "0001" then
                            state_next <= LOCKED_1;

                        else
                            state_next <= LOCKED_0;
                            sad_start <= '1';
                        end if;

                    end if;


                ------------------------------------
                -- SIFFRA 2
                ------------------------------------

                when LOCKED_1 =>

                    if btnr_tick = '1' then

                        if sw = "0010" then
                            state_next <= LOCKED_2;

                        else
                            state_next <= LOCKED_0;
                            sad_start <= '1';
                        end if;

                    end if;


                ------------------------------------
                -- SIFFRA 3
                ------------------------------------

                when LOCKED_2 =>

                    if btnr_tick = '1' then

                        if sw = "0011" then
                            state_next <= LOCKED_3;

                        else
                            state_next <= LOCKED_0;
                            sad_start <= '1';
                        end if;

                    end if;


                ------------------------------------
                -- SIFFRA 4
                ------------------------------------

                when LOCKED_3 =>

                    if btnr_tick = '1' then

                        if sw = "0100" then
                            state_next <= UNLOCKED;
                            happy_start <= '1';

                        else
                            state_next <= LOCKED_0;
                            sad_start <= '1';
                        end if;

                    end if;


                ------------------------------------
                -- LÅS ÖPPET
                ------------------------------------

                when UNLOCKED =>

                    state_next <= UNLOCKED;

            end case;

        end if;

    end process;


    ------------------------------------------------
    -- LED STATUS
    --
    -- led(0) = LD0 = LAST
    -- led(1) = LD1 = OPPET
    ------------------------------------------------

    process(state_reg)
    begin

        led <= "01";

        if state_reg = UNLOCKED then
            led <= "10";
        end if;

    end process;


    ------------------------------------------------
    -- 7-SEGMENT DISPLAY
    -- Visar aktuell switchsiffra
    -- Anvander hogra displaypositionen
    ------------------------------------------------

    process(sw)
    begin

        -- Aktiv hogra displaypositionen
        an <= "1110";

        -- Decimalpunkt av
        dp <= '1';

        case sw is

            when "0000" =>
                seg <= "1000000";

            when "0001" =>
                seg <= "1111001";

            when "0010" =>
                seg <= "0100100";

            when "0011" =>
                seg <= "0110000";

            when "0100" =>
                seg <= "0011001";

            when "0101" =>
                seg <= "0010010";

            when "0110" =>
                seg <= "0000010";

            when "0111" =>
                seg <= "1111000";

            when "1000" =>
                seg <= "0000000";

            when "1001" =>
                seg <= "0010000";

            when others =>
                seg <= "1111111";

        end case;

    end process;


    ------------------------------------------------
    -- SOUND GENERATOR
    -- System clock: 100 MHz
    --
    -- Glad ton: ca 2632 Hz
    -- Sorgsen ton: ca 1316 Hz
    ------------------------------------------------

    process(clk)
    begin

        if rising_edge(clk) then

            if reset = '1' then

                tone_count <= 0;
                sound_time <= 0;
                tone_half_period <= 19000;
                buzzer_reg <= '0';


            elsif happy_start = '1' then

                -- Glad ton, cirka 0.1 sekund

                tone_half_period <= 19000;
                sound_time <= 10000000;
                tone_count <= 0;
                buzzer_reg <= '0';


            elsif sad_start = '1' then

                -- Sorgsen ton, cirka 0.3 sekund

                tone_half_period <= 38000;
                sound_time <= 30000000;
                tone_count <= 0;
                buzzer_reg <= '0';


            elsif sound_time > 0 then

                sound_time <= sound_time - 1;

                if tone_count = tone_half_period - 1 then

                    tone_count <= 0;
                    buzzer_reg <= not buzzer_reg;

                else

                    tone_count <= tone_count + 1;

                end if;


            else

                tone_count <= 0;
                buzzer_reg <= '0';

            end if;

        end if;

    end process;


    ------------------------------------------------
    -- BUZZER OUTPUT
    ------------------------------------------------

    buzzer <= buzzer_reg;

end Behavioral;
