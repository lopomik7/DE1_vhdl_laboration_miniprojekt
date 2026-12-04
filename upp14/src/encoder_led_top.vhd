library ieee;
use ieee.std_logic_1164.all;

-- Rotary encoder styr ett 16-bitars svepande en-bitars LED-mönster.
-- enc_A ansluts till JA1 och enc_B till JA2. Gemensam anslutning C
-- kopplas till GND. Pull-up aktiveras i XDC-filen.
entity encoder_led_top is
    generic (
        DEBOUNCE_CYCLES : positive := 1_000_000
    );
    port (
        clk    : in  std_logic;
        enc_A  : in  std_logic;
        enc_B  : in  std_logic;
        led    : out std_logic_vector(15 downto 0)
    );
end entity;

architecture rtl of encoder_led_top is
    signal enc_a_db : std_logic;
    signal enc_b_meta : std_logic := '1';
    signal enc_b_sync : std_logic := '1';
    signal enc_a_prev : std_logic := '1';
    signal led_reg    : std_logic_vector(15 downto 0) := x"8000";
begin
    -- A-kanalen avstudsas med en separat FSMD-enhet.
    debounce_a : entity work.debounce_fsmd
        generic map (STABLE_CYCLES => DEBOUNCE_CYCLES)
        port map (
            clk       => clk,
            signal_in => enc_A,
            signal_db => enc_a_db
        );

    -- B-kanalen synkroniseras för riktningsavläsning.
    process (clk)
    begin
        if rising_edge(clk) then
            enc_b_meta <= enc_B;
            enc_b_sync <= enc_b_meta;
        end if;
    end process;

    -- En stigande flank på avstudsade A ger ett encoder-tick.
    -- När A leder B är B låg vid A:s stigande flank: flytta mot LD0.
    -- När B leder A är B hög vid A:s stigande flank: flytta mot LD15.
    process (clk)
    begin
        if rising_edge(clk) then
            enc_a_prev <= enc_a_db;

            if enc_a_prev = '0' and enc_a_db = '1' then
                if enc_b_sync = '0' then
                    -- Rotera en lysande bit ett steg mot LD0.
                    led_reg <= led_reg(0) & led_reg(15 downto 1);
                else
                    -- Rotera en lysande bit ett steg mot LD15.
                    led_reg <= led_reg(14 downto 0) & led_reg(15);
                end if;
            end if;
        end if;
    end process;

    led <= led_reg;
end architecture;
