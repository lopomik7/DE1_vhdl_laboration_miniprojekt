-- Detta är huvudkomponenten som kopplar ihop samtliga block.
--     Entity: bin_to_bcd
--
--     Ingång: bin(7 downto 0)
--
--     Utgångar: bcd0, bcd1, bcd2 (4 bitar vardera).
--
--     bcd0 = ental, bcd1 = tiotal, bcd2 = hundratal.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter_sseg_top is
    port (
        clk     : in  std_logic;
        switch  : in  std_logic;
        reset   : in  std_logic;

        an      : out std_logic_vector(3 downto 0);
        sseg    : out std_logic_vector(6 downto 0);
        LEDs    : out std_logic_vector(7 downto 0)
    );
end entity counter_sseg_top;

architecture structural of counter_sseg_top is

    -- Räknarens utgång
    signal count_value : std_logic_vector(29 downto 0);

    -- Binärt värde till BCD
    signal binary_value : unsigned(7 downto 0);

    -- BCD-siffror
    signal bcd0 : unsigned(3 downto 0);
    signal bcd1 : unsigned(3 downto 0);
    signal bcd2 : unsigned(3 downto 0);

    -- Multiplexer
    signal mux_bcd : std_logic_vector(3 downto 0);
    signal mux_sel : std_logic_vector(1 downto 0);

begin

    -- 30-bitars räknare
    counter_inst : entity work.counter
        port map (
            clk    => clk,
            switch => switch,
            reset  => reset,
            count  => count_value
        );

    -- De åtta mest signifikanta bitarna
    binary_value <= unsigned(count_value(29 downto 22));

    -- Binär till BCD
    bin_to_bcd_inst : entity work.bin_to_bcd
        port map (
            bin  => binary_value,
            bcd0 => bcd0,
            bcd1 => bcd1,
            bcd2 => bcd2
        );

    -- 3-till-1 multiplexer
    mux_inst : entity work.mux_31
        generic map (
            DIVISOR => 100000
        )
        port map (
            clk     => clk,
            bcd0    => std_logic_vector(bcd0),
            bcd1    => std_logic_vector(bcd1),
            bcd2    => std_logic_vector(bcd2),
            bcd_out => mux_bcd,
            sel     => mux_sel
        );

    -- 2-till-4 dekoder
    decoder_inst : entity work.dec_24
        port map (
            sel => mux_sel,
            an  => an
        );

    -- BCD till 7-segment
    sseg_inst : entity work.bcd_to_sseg
        port map (
            bcd  => mux_bcd,
            sseg => sseg
        );

    -- Visa binärvärdet på lysdioderna
    LEDs <= count_value(29 downto 22);

end architecture structural;
