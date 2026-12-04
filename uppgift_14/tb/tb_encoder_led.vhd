library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_encoder_led is
end tb_encoder_led;

architecture sim of tb_encoder_led is

    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';

    signal enc_A : std_logic := '0';
    signal enc_B : std_logic := '0';

    signal led : std_logic_vector(15 downto 0);

    constant CLK_PERIOD : time := 10 ns;

begin

    -- Klocka: 100 MHz
    clk <= not clk after CLK_PERIOD / 2;

    -- Modulen vi testar
    uut : entity work.encoder_led
        generic map (
            DEBOUNCE_N => 3
        )
        port map (
            clk   => clk,
            reset => reset,
            enc_A => enc_A,
            enc_B => enc_B,
            led   => led
        );

    stim_proc : process
    begin

        ------------------------------------------------
        -- TEST 1: RESET
        ------------------------------------------------

        reset <= '1';
        enc_A <= '0';
        enc_B <= '0';

        wait for 50 ns;

        reset <= '0';

        wait for 20 ns;

        assert led = "0000000010000000"
            report "FEL TEST 1: LD7 lyser inte efter reset"
            severity failure;

        report "TEST 1 GODKAND: LD7 lyser";


        ------------------------------------------------
        -- TEST 2: ROTATION AT ENA HALLET
        ------------------------------------------------

        enc_B <= '0';
        enc_A <= '1';

        wait for 300 ns;

        assert led = "0000000100000000"
            report "FEL TEST 2: LED flyttades inte till LD8"
            severity failure;

        report "TEST 2 GODKAND: LD8 lyser";


        ------------------------------------------------
        -- TEST 3: KORT STUDSNING
        ------------------------------------------------

        enc_A <= '0';
        wait for 20 ns;

        enc_A <= '1';
        wait for 20 ns;

        enc_A <= '0';

        wait for 300 ns;

        assert led = "0000000100000000"
            report "FEL TEST 3: Studsning andrade LED-monstret"
            severity failure;

        report "TEST 3 GODKAND: Studsning filtrerades";


        ------------------------------------------------
        -- TEST 4: ROTATION AT MOTSATT HALL
        ------------------------------------------------

        wait for 100 ns;

        enc_B <= '1';
        enc_A <= '1';

        wait for 300 ns;

        assert led = "0000000010000000"
            report "FEL TEST 4: LED flyttades inte tillbaka till LD7"
            severity failure;

        report "TEST 4 GODKAND: LD7 lyser igen";


        ------------------------------------------------
        -- TEST 5: KONTROLLERA ATT ENDAST EN LED LYSER
        ------------------------------------------------

        assert led(7) = '1'
            report "FEL TEST 5: LD7 ar slackt"
            severity failure;

        assert led(15 downto 8) = "00000000"
            report "FEL TEST 5: Ovantade LED ar tanda"
            severity failure;

        assert led(6 downto 0) = "0000000"
            report "FEL TEST 5: Ovantade LED ar tanda"
            severity failure;

        report "TEST 5 GODKAND: Endast LD7 lyser";


        ------------------------------------------------
        -- TEST 6: FLYTTA FRAN LD7 TILL LD0
        ------------------------------------------------

        -- B = 1 flyttar pricken mot LD0
        enc_B <= '1';

        -- Sju giltiga steg:
        -- LD7 -> LD6 -> LD5 -> ... -> LD0

        for i in 1 to 7 loop

            enc_A <= '0';
            wait for 150 ns;

            enc_A <= '1';
            wait for 150 ns;

        end loop;

        assert led = "0000000000000001"
            report "FEL TEST 6: Pricken kom inte till LD0"
            severity failure;

        report "TEST 6 GODKAND: LD7 till LD0";


        ------------------------------------------------
        -- TEST 7: CIRKULAR SKIFTNING LD0 TILL LD15
        ------------------------------------------------

        -- Fortsatt samma riktning
        enc_A <= '0';
        wait for 150 ns;

        enc_A <= '1';
        wait for 150 ns;

        assert led = "1000000000000000"
            report "FEL TEST 7: LD0 flyttades inte till LD15"
            severity failure;

        report "TEST 7 GODKAND: LD0 till LD15";


        ------------------------------------------------
        -- TEST 8: CIRKULAR SKIFTNING LD15 TILL LD0
        ------------------------------------------------

        -- Byt riktning
        enc_B <= '0';

        enc_A <= '0';
        wait for 150 ns;

        enc_A <= '1';
        wait for 150 ns;

        assert led = "0000000000000001"
            report "FEL TEST 8: LD15 flyttades inte till LD0"
            severity failure;

        report "TEST 8 GODKAND: LD15 till LD0";


        ------------------------------------------------
        -- SLUTRESULTAT
        ------------------------------------------------

        assert led = "0000000000000001"
            report "FEL: Slutresultatet ar fel"
            severity failure;

        report "======================================";
        report "ALLA 8 TESTER GODKANDA!";
        report "LED-SKIFTREGISTRET FUNGERAR KORREKT!";
        report "======================================";

        wait;

    end process;

end sim;
