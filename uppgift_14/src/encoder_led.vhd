library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity encoder_led is
    generic (
        -- Avstudsningsparametern
        -- Standardvärde 21 för riktig hårdvara
        DEBOUNCE_N : integer := 21
    );

    port (
        clk     : in  std_logic;
        reset   : in  std_logic;

        enc_A   : in  std_logic;
        enc_B   : in  std_logic;

        led     : out std_logic_vector(15 downto 0)
    );
end encoder_led;

architecture Behavioral of encoder_led is

    -- Signaler från avstudsningskretsen
    signal db_level : std_logic;
    signal db_tick  : std_logic;

    -- 16-bitars skiftregister
    signal led_reg : std_logic_vector(15 downto 0);

begin

    ------------------------------------------------
    -- AVSTUDSNINGSKRETS
    ------------------------------------------------

    debounce_inst : entity work.debounce
        generic map (
            N => DEBOUNCE_N
        )
        port map (
            clk      => clk,
            reset    => reset,
            sw       => enc_A,
            db_level => db_level,
            db_tick  => db_tick
        );


    ------------------------------------------------
    -- LED-SKIFTREGISTER
    ------------------------------------------------

    process(clk, reset)
    begin

        if reset = '1' then

            -- Börja med LD7 tänd
            led_reg <= "0000000010000000";

        elsif rising_edge(clk) then

            -- Skifta endast när debounce ger ett tick
            if db_tick = '1' then

                if enc_B = '0' then

                    -- Flytta pricken åt vänster
                    led_reg <= led_reg(14 downto 0) & led_reg(15);

                else

                    -- Flytta pricken åt höger
                    led_reg <= led_reg(0) & led_reg(15 downto 1);

                end if;

            end if;

        end if;

    end process;


    ------------------------------------------------
    -- UTGÅNGAR
    ------------------------------------------------

    led <= led_reg;

end Behavioral;
