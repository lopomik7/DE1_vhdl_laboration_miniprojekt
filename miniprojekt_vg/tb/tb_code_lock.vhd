library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_code_lock is
end tb_code_lock;

architecture test of tb_code_lock is

    constant CLK_PERIOD : time := 10 ns;

    signal clk     : std_logic := '0';
    signal reset   : std_logic := '0';
    signal btnl    : std_logic := '0';

    signal enc_A   : std_logic := '0';
    signal enc_B   : std_logic := '0';
    signal enc_SW  : std_logic := '1';

    signal led     : std_logic_vector(1 downto 0);
    signal seg     : std_logic_vector(6 downto 0);
    signal an      : std_logic_vector(3 downto 0);
    signal dp      : std_logic;
    signal buzzer  : std_logic;

begin

    clk <= not clk after CLK_PERIOD / 2;

    ------------------------------------------------
    -- DEVICE UNDER TEST
    ------------------------------------------------

    uut : entity work.code_lock
        generic map (
            DEBOUNCE_N    => 2,
            TIMEOUT_CYCLES => 1000
        )
        port map (
            clk     => clk,
            reset   => reset,
            btnl    => btnl,
            enc_A   => enc_A,
            enc_B   => enc_B,
            enc_btn => enc_SW,
            led     => led,
            seg     => seg,
            an      => an,
            dp      => dp,
            buzzer  => buzzer
        );

    ------------------------------------------------
    -- TESTBENCH
    ------------------------------------------------

    process

        procedure wait_clocks(n : natural) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
            end loop;
            wait for 1 ns;
        end procedure;


        procedure do_reset is
        begin
            reset <= '1';
            wait_clocks(5);

            reset <= '0';
            wait_clocks(10);
        end procedure;


        ------------------------------------------------
        -- ROTATION RIGHT
        ------------------------------------------------

        procedure rotate_right is
        begin
            enc_B <= '0';

            wait_clocks(2);

            enc_A <= '1';
            wait_clocks(10);

            enc_A <= '0';
            wait_clocks(10);
        end procedure;


        ------------------------------------------------
        -- ROTATION LEFT
        ------------------------------------------------

        procedure rotate_left is
        begin
            enc_B <= '1';

            wait_clocks(2);

            enc_A <= '1';
            wait_clocks(10);

            enc_A <= '0';
            wait_clocks(10);
        end procedure;


        ------------------------------------------------
        -- ENTER DIGIT
        ------------------------------------------------

        procedure enter_digit is
        begin
            enc_SW <= '0';
            wait_clocks(10);

            enc_SW <= '1';
            wait_clocks(10);
        end procedure;


        ------------------------------------------------
        -- PRESS BTNL
        ------------------------------------------------

        procedure press_lock is
        begin
            btnl <= '1';
            wait_clocks(10);

            btnl <= '0';
            wait_clocks(10);
        end procedure;


        ------------------------------------------------
        -- CHECK DISPLAY
        ------------------------------------------------

        procedure check_digit(
            expected : std_logic_vector(6 downto 0);
            message  : string
        ) is
        begin
            wait_clocks(10);

            assert seg = expected
                report message
                severity error;
        end procedure;


        ------------------------------------------------
        -- CHECK BUZZER
        ------------------------------------------------

        procedure check_buzzer is
        begin
            wait on buzzer for 5 ms;

            assert buzzer'event
                report "FEL: Summern genererade ingen ton"
                severity error;
        end procedure;


    begin

        ------------------------------------------------
        -- TEST 1: RESET
        ------------------------------------------------

        report "TEST 1: RESET";

        enc_SW <= '1';
        btnl <= '0';

        do_reset;

        assert led = "01"
            report "FEL: Laset ska vara last efter reset"
            severity error;


        ------------------------------------------------
        -- TEST 2: COUNT UP
        -- 0 -> 1 -> 2 -> 3
        ------------------------------------------------

        report "TEST 2: RAKNA UPPAT";

        rotate_right;
        check_digit("1111001", "FEL: Visar inte 1");

        rotate_right;
        check_digit("0100100", "FEL: Visar inte 2");

        rotate_right;
        check_digit("0110000", "FEL: Visar inte 3");

        report "TEST 2 GODKANT";


        ------------------------------------------------
        -- TEST 3: COUNT DOWN
        -- 3 -> 2 -> 1 -> 0
        ------------------------------------------------

        report "TEST 3: RAKNA NEDAT";

        rotate_left;
        check_digit("0100100", "FEL: Kunde inte rakna fran 3 till 2");

        rotate_left;
        check_digit("1111001", "FEL: Kunde inte rakna fran 2 till 1");

        rotate_left;
        check_digit("1000000", "FEL: Kunde inte rakna fran 1 till 0");

        report "TEST 3 GODKANT";


        ------------------------------------------------
        -- TEST 4: RIGHT WRAPAROUND
        -- 0 -> 1 -> ... -> 9 -> 0
        ------------------------------------------------

        report "TEST 4: OVERGANG 9 TILL 0";

        do_reset;

        for i in 1 to 9 loop
            rotate_right;
        end loop;

        check_digit("0010000", "FEL: Kunde inte rakna upp till 9");

        rotate_right;

        check_digit("1000000", "FEL: 9 gick inte tillbaka till 0");

        report "TEST 4 GODKANT";


        ------------------------------------------------
        -- TEST 5: LEFT WRAPAROUND
        -- 0 -> 9
        ------------------------------------------------

        report "TEST 5: OVERGANG 0 TILL 9";

        do_reset;

        rotate_left;

        check_digit("0010000", "FEL: 0 gick inte tillbaka till 9");

        report "TEST 5 GODKANT";


        ------------------------------------------------
        -- TEST 6: MULTIPLE ROTATIONS
        ------------------------------------------------

        report "TEST 6: FLERA ROTATIONER";

        do_reset;

        rotate_right;
        rotate_right;
        rotate_right;
        rotate_right;
        rotate_right;

        check_digit("0010010", "FEL: Visar inte 5");

        rotate_left;
        check_digit("0011001", "FEL: Visar inte 4 efter bakat rotation");

        rotate_left;
        check_digit("0110000", "FEL: Visar inte 3 efter bakat rotation");

        report "TEST 6 GODKANT";


        ------------------------------------------------
        -- TEST 7: ENCODER DEBOUNCE
        -- Korta pulser ska inte registreras.
        ------------------------------------------------

        report "TEST 7: ENCODER AVSTUDSNING";

        do_reset;

        enc_B <= '0';

        -- Kort puls
        enc_A <= '1';
        wait for 1 ns;
        enc_A <= '0';
        wait for 1 ns;

        -- Ytterligare studs
        enc_A <= '1';
        wait for 1 ns;
        enc_A <= '0';
        wait for 1 ns;

        -- Ytterligare studs
        enc_A <= '1';
        wait for 1 ns;
        enc_A <= '0';

        wait_clocks(20);

        check_digit(
            "1000000",
            "FEL: Kortvariga encoderpulser registrerades"
        );

        -- En riktig rotation ska fortfarande fungera
        rotate_right;

        check_digit(
            "1111001",
            "FEL: Encoder fungerar inte efter avstudsningstest"
        );

        report "TEST 7 GODKANT";



        ------------------------------------------------
        -- TEST 8: ENCODER BUTTON DEBOUNCE
        -- Ett tryck med studs ska registreras exakt en gång.
        ------------------------------------------------

        report "TEST 8: ENCODERKNAPP AVSTUDSNING";

        do_reset;

        -- Valj siffra 1
        rotate_right;

        check_digit(
            "1111001",
            "FEL: Kunde inte valja siffra 1"
        );

        -- Tryck pa encoderknappen
        enc_SW <= '0';
        wait_clocks(10);

        -- Studs vid knappslapp
        enc_SW <= '1';
        wait for 1 ns;

        enc_SW <= '0';
        wait for 1 ns;

        enc_SW <= '1';
        wait for 1 ns;

        enc_SW <= '0';
        wait for 1 ns;

        enc_SW <= '1';

        -- Vanta tills debounce ar fardig
        wait_clocks(20);

        -- Om knappen registrerats korrekt ska FSM
        -- ha accepterat den forsta siffran.

        -- Mata in siffra 2
        rotate_right;
        enter_digit;

        -- Mata in siffra 3
        rotate_right;
        enter_digit;

        -- Mata in siffra 4
        rotate_right;
        enter_digit;

        wait_clocks(20);

        -- Om studs gav flera registreringar ska
        -- felaktig kod ha registrerats.

        assert led = "10"
            report "FEL: Encoderknappens studs orsakade felaktig registrering"
            severity error;

        report "TEST 8 GODKANT";


        ------------------------------------------------
        -- TEST 9: BTNL DEBOUNCE
        ------------------------------------------------

        report "TEST 9: BTNL AVSTUDSNING";

        do_reset;

        -- Ett langt knapptryck
        btnl <= '1';
        wait_clocks(10);

        -- Studs vid slapp
        btnl <= '0';
        wait for 1 ns;

        btnl <= '1';
        wait for 1 ns;

        btnl <= '0';
        wait for 1 ns;

        btnl <= '1';
        wait for 1 ns;

        btnl <= '0';

        wait_clocks(20);

        assert led = "01"
            report "FEL: Laset ar inte last efter BTNL"
            severity error;

        report "TEST 9 GENOMFORT";


        ------------------------------------------------
        -- TEST 10: WRONG CODE
        ------------------------------------------------

        report "TEST 10: FELAKTIG KOD";

        do_reset;

        -- Siffra 1
        rotate_right;
        enter_digit;

        -- Siffra 3
        rotate_right;
        rotate_right;
        enter_digit;

        -- Siffra 1
        rotate_left;
        rotate_left;
        enter_digit;

        -- Siffra 2
        rotate_right;
        enter_digit;

        wait_clocks(20);

        assert led = "01"
            report "FEL: Laset oppnades med fel kod"
            severity error;

        report "TEST 10 GODKANT";


        ------------------------------------------------
        -- TEST 11: CORRECT CODE 1-2-3-4
        ------------------------------------------------

        report "TEST 11: KORREKT KOD";

        do_reset;

        -- Siffra 1
        rotate_right;       -- 0 -> 1
        check_digit("1111001", "FEL: Siffra 1");
        enter_digit;

        -- Siffra 2
        rotate_right;       -- 1 -> 2
        check_digit("0100100", "FEL: Siffra 2");
        enter_digit;

        -- Siffra 3
        rotate_right;       -- 2 -> 3
        check_digit("0110000", "FEL: Siffra 3");
        enter_digit;

        -- Siffra 4
        rotate_right;       -- 3 -> 4
        check_digit("0011001", "FEL: Siffra 4");
        enter_digit;

        wait_clocks(20);

        assert led = "10"
            report "FEL: Laset oppnades inte med ratt kod"
            severity error;

        report "TEST 11 GODKANT";


        ------------------------------------------------
        -- TEST 12: HAPPY MELODY
        ------------------------------------------------

        report "TEST 12: GLAD MELODI";

        check_buzzer;

        report "TEST 12 GODKANT";


        ------------------------------------------------
        -- TEST 13: LOCK WITH BTNL
        ------------------------------------------------

        report "TEST 13: LAS MED BTNL";

        press_lock;

        wait_clocks(20);

        assert led = "01"
            report "FEL: BTNL laste inte laset"
            severity error;

        report "TEST 13 GODKANT";


        ------------------------------------------------
        -- TEST 14: TIMEOUT
        ------------------------------------------------

        report "TEST 14: TIMEOUT";

        do_reset;

        -- Mata in forsta siffran
        rotate_right;
        enter_digit;

        -- TIMEOUT_CYCLES = 1000
        -- CLK_PERIOD = 10 ns
        -- Timeout = 10 us

        wait for 12 us;

        assert led = "01"
            report "FEL: Laset atergick inte till last efter timeout"
            severity error;

        report "TEST 14 GODKANT";


        ------------------------------------------------
        -- TEST 15: RESET DURING OPERATION
        ------------------------------------------------

        report "TEST 15: RESET UNDER ANVANDNING";

        do_reset;

        rotate_right;
        enter_digit;

        rotate_right;
        enter_digit;

        -- Reset mitt under kodinmatning
        do_reset;

        assert led = "01"
            report "FEL: Reset aterstallde inte laset"
            severity error;

        -- Kontrollera att encodern borjar om fran 0
        rotate_right;

        check_digit(
            "1111001",
            "FEL: Encoder aterstalldes inte korrekt efter reset"
        );

        report "TEST 15 GODKANT";


        ------------------------------------------------
        -- ALL TESTS COMPLETE
        ------------------------------------------------

        report "********************************";
        report "ALLA TESTER GODKANDA!";
        report "********************************";

        wait;

    end process;

end test;
