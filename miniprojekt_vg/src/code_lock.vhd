-- Miniprojekt VG: Kodlås Deluxe Deluxe
-- Basys3
--
-- Kod: 1-2-3-4
--
-- LD0: Låset är låst
-- LD1: Låset är öppet
-- BTNL: Låser
-- Encoder: Valj siffra 0-9
-- Encoder SW: Bekrafta vald siffra
-- BTNC: Reset
--
-- Timeout: 5 sekunder per siffra
-- FSM: Synkron tillstandsmaskin med tva processer

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity code_lock is
    generic (
        DEBOUNCE_N : integer := 21;
        TIMEOUT_CYCLES : integer := 500000000
    );

    port (
        clk     : in  std_logic;
        reset   : in  std_logic;

        btnl    : in  std_logic;

        enc_A   : in  std_logic;
        enc_B   : in  std_logic;
        enc_btn : in  std_logic;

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

    signal btnl_tick : std_logic;
    signal btnl_level : std_logic;

    signal enc_tick : std_logic;
    signal enc_level : std_logic;

    signal enc_btn_tick : std_logic;
    signal enc_btn_level : std_logic;


    ------------------------------------------------
    -- ENCODER
    ------------------------------------------------

    signal digit_reg : unsigned(3 downto 0) :=
        (others => '0');

    signal enc_b_sync1 : std_logic := '0';
    signal enc_b_sync2 : std_logic := '0';

    signal enc_a_previous : std_logic := '0';

    signal digit_tick : std_logic;


    ------------------------------------------------
    -- TIMEOUT
    ------------------------------------------------

    signal timeout_count :
        integer range 0 to TIMEOUT_CYCLES := 0;

    signal timeout_expired : std_logic;


    ------------------------------------------------
    -- SOUND
    ------------------------------------------------

    signal happy_start : std_logic;
    signal sad_start : std_logic;

    signal buzzer_reg : std_logic := '0';

    signal melody_active : std_logic := '0';
    signal melody_type : std_logic := '0';

    signal note_index : integer range 0 to 2 := 0;

    signal note_timer :
        integer range 0 to 15000000 := 0;

    signal tone_count :
        integer range 0 to 400000 := 0;

    signal tone_half_period :
        integer range 1 to 400000 := 191131;


begin

    ------------------------------------------------
    -- DEBOUNCE BTNL
    ------------------------------------------------

    debounce_lock : entity work.debounce
        generic map (
            N => DEBOUNCE_N
        )
        port map (
            clk => clk,
            reset => reset,
            sw => btnl,
            db_level => btnl_level,
            db_tick => btnl_tick
        );


    ------------------------------------------------
    -- DEBOUNCE ENCODER A
    ------------------------------------------------

    debounce_encoder : entity work.debounce
        generic map (
            N => DEBOUNCE_N
        )
        port map (
            clk => clk,
            reset => reset,
            sw => enc_A,
            db_level => enc_level,
            db_tick => enc_tick
        );


    ------------------------------------------------
    -- DEBOUNCE ENCODER BUTTON
    -- Knappen ar aktiv låg
    ------------------------------------------------

    debounce_encoder_button : entity work.debounce
        generic map (
            N => DEBOUNCE_N
        )
        port map (
            clk => clk,
            reset => reset,
            sw => not enc_btn,
            db_level => enc_btn_level,
            db_tick => enc_btn_tick
        );


    ------------------------------------------------
    -- SYNKRONISERING ENCODER B
    ------------------------------------------------

    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                enc_b_sync1 <= '0';
                enc_b_sync2 <= '0';

            else
                enc_b_sync1 <= enc_B;
                enc_b_sync2 <= enc_b_sync1;

            end if;

        end if;
    end process;


    ------------------------------------------------
    -- ROTARY ENCODER
    -- Rotera höger: öka siffran
    -- Rotera vänster: minska siffran
    ------------------------------------------------

    process(clk)
    begin

        if rising_edge(clk) then

            if reset = '1' then

                digit_reg <= (others => '0');
                enc_a_previous <= '0';

            else

                enc_a_previous <= enc_level;

                if enc_tick = '1' then

                    if enc_b_sync2 = '0' then

                        if digit_reg = 9 then
                            digit_reg <= (others => '0');
                        else
                            digit_reg <= digit_reg + 1;
                        end if;

                    else

                        if digit_reg = 0 then
                            digit_reg <= to_unsigned(9, 4);
                        else
                            digit_reg <= digit_reg - 1;
                        end if;

                    end if;

                end if;

            end if;

        end if;

    end process;


    ------------------------------------------------
    -- DIGIT INPUT PULSE
    ------------------------------------------------

    digit_tick <= enc_btn_tick;


    ------------------------------------------------
    -- FSM PROCESS 1
    -- REGISTER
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
    -- FSM PROCESS 2
    -- NEXT STATE LOGIC
    ------------------------------------------------

    process(state_reg, digit_reg, digit_tick,
            btnl_tick, timeout_expired)
    begin

        state_next <= state_reg;

        happy_start <= '0';
        sad_start <= '0';


        if btnl_tick = '1' then

            state_next <= LOCKED_0;
            sad_start <= '1';

        elsif timeout_expired = '1' then

            state_next <= LOCKED_0;
            sad_start <= '1';

        else

            case state_reg is

                ------------------------------------
                -- SIFFRA 1
                ------------------------------------

                when LOCKED_0 =>

                    if digit_tick = '1' then

                        if digit_reg = 1 then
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

                    if digit_tick = '1' then

                        if digit_reg = 2 then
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

                    if digit_tick = '1' then

                        if digit_reg = 3 then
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

                    if digit_tick = '1' then

                        if digit_reg = 4 then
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
    -- TIMEOUT COUNTER
    -- Fem sekunder vid 100 MHz
    ------------------------------------------------

    process(clk)
    begin

        if rising_edge(clk) then

            if reset = '1' then

                timeout_count <= 0;

            elsif btnl_tick = '1' then

                timeout_count <= 0;

            elsif state_reg = LOCKED_0 or
                  state_reg = UNLOCKED then

                timeout_count <= 0;

            elsif digit_tick = '1' then

                timeout_count <= 0;

            elsif timeout_count < TIMEOUT_CYCLES then

                timeout_count <= timeout_count + 1;

            end if;

        end if;

    end process;


    timeout_expired <= '1'
        when timeout_count = TIMEOUT_CYCLES
        else '0';


    ------------------------------------------------
    -- LED STATUS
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
    -- Visar vald siffra
    ------------------------------------------------

    process(digit_reg)
    begin

        an <= "1110";
        dp <= '1';

        case to_integer(digit_reg) is

            when 0 =>
                seg <= "1000000";

            when 1 =>
                seg <= "1111001";

            when 2 =>
                seg <= "0100100";

            when 3 =>
                seg <= "0110000";

            when 4 =>
                seg <= "0011001";

            when 5 =>
                seg <= "0010010";

            when 6 =>
                seg <= "0000010";

            when 7 =>
                seg <= "1111000";

            when 8 =>
                seg <= "0000000";

            when 9 =>
                seg <= "0010000";

            when others =>
                seg <= "1111111";

        end case;

    end process;


    ------------------------------------------------
    -- MELODY GENERATOR
    -- Glad: C4, E4, G4
    -- Sorgsen: A3, F3, D3
    -- Varje ton: 0.15 sekunder
    ------------------------------------------------

    process(clk)
    begin

        if rising_edge(clk) then

            if reset = '1' then

                melody_active <= '0';
                melody_type <= '0';

                note_index <= 0;
                note_timer <= 0;

                tone_count <= 0;
                tone_half_period <= 191131;

                buzzer_reg <= '0';


            elsif happy_start = '1' then

                melody_active <= '1';
                melody_type <= '0';

                note_index <= 0;
                note_timer <= 0;

                tone_count <= 0;
                tone_half_period <= 191131;

                buzzer_reg <= '0';


            elsif sad_start = '1' then

                melody_active <= '1';
                melody_type <= '1';

                note_index <= 0;
                note_timer <= 0;

                tone_count <= 0;
                tone_half_period <= 113636;

                buzzer_reg <= '0';


            elsif melody_active = '1' then

                if note_timer = 14999999 then

                    note_timer <= 0;
                    tone_count <= 0;
                    buzzer_reg <= '0';

                    if note_index = 2 then

                        melody_active <= '0';
                        note_index <= 0;

                    else

                        note_index <= note_index + 1;

                    end if;

                else

                    note_timer <= note_timer + 1;

                    if tone_count = tone_half_period - 1 then

                        tone_count <= 0;
                        buzzer_reg <= not buzzer_reg;

                    else

                        tone_count <= tone_count + 1;

                    end if;

                end if;


                ------------------------------------
                -- GLAD MELODI
                ------------------------------------

                if melody_type = '0' then

                    case note_index is

                        when 0 =>
                            tone_half_period <= 191131;

                        when 1 =>
                            tone_half_period <= 151686;

                        when 2 =>
                            tone_half_period <= 127552;

                        when others =>
                            tone_half_period <= 191131;

                    end case;


                ------------------------------------
                -- SORGSEN MELODI
                ------------------------------------

                else

                    case note_index is

                        when 0 =>
                            tone_half_period <= 227273;

                        when 1 =>
                            tone_half_period <= 286533;

                        when 2 =>
                            tone_half_period <= 340599;

                        when others =>
                            tone_half_period <= 227273;

                    end case;

                end if;


            else

                note_timer <= 0;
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
