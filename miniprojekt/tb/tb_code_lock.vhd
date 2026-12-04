library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_code_lock is
end tb_code_lock;


architecture sim of tb_code_lock is

    signal clk : std_logic := '0';
    signal reset : std_logic := '0';

    signal btnl : std_logic := '0';
    signal btnr : std_logic := '0';

    signal sw : std_logic_vector(3 downto 0) := "0000";

    -- Tva LED-utgangar
    signal led : std_logic_vector(1 downto 0);

    signal seg : std_logic_vector(6 downto 0);
    signal an : std_logic_vector(3 downto 0);
    signal dp : std_logic;

    signal buzzer : std_logic;

    constant CLK_PERIOD : time := 10 ns;

begin

    ------------------------------------------------
    -- CLOCK
    ------------------------------------------------

    clk <= not clk after CLK_PERIOD / 2;


    ------------------------------------------------
    -- DEVICE UNDER TEST
    ------------------------------------------------

    uut : entity work.code_lock

        generic map (
            DEBOUNCE_N => 4
        )

        port map (
            clk => clk,
            reset => reset,

            btnl => btnl,
            btnr => btnr,

            sw => sw,

            led => led,

            seg => seg,
            an => an,
            dp => dp,

            buzzer => buzzer
        );


    ------------------------------------------------
    -- TEST PROCESS
    ------------------------------------------------

    process

        procedure press_right is
        begin

            btnr <= '1';

            wait for 250 ns;

            btnr <= '0';

            wait for 250 ns;

        end procedure;


        procedure enter_digit (
            digit : std_logic_vector(3 downto 0)
        ) is
        begin

            sw <= digit;

            wait for 50 ns;

            press_right;

        end procedure;


    begin

        ------------------------------------------------
        -- RESET
        ------------------------------------------------

        report "RESET";

        reset <= '1';

        wait for 100 ns;

        reset <= '0';

        wait for 100 ns;


        assert led = "01"
            report "ERROR: Lock should start locked"
            severity error;


        ------------------------------------------------
        -- TEST 1: CORRECT CODE 1234
        ------------------------------------------------

        report "TEST 1: Entering correct code 1234";

        enter_digit("0001");
        enter_digit("0010");
        enter_digit("0011");
        enter_digit("0100");

        wait for 50 ns;

        assert led = "10"
            report "ERROR: Correct code did not unlock"
            severity error;

        report "PASS: Correct code unlocked the lock";


        ------------------------------------------------
        -- TEST 2: LOCK WITH BTNL
        ------------------------------------------------

        report "TEST 2: Locking with BTNL";

        btnl <= '1';

        wait for 250 ns;

        btnl <= '0';

        wait for 250 ns;

        assert led = "01"
            report "ERROR: BTNL did not lock the lock"
            severity error;

        report "PASS: BTNL locked the lock";


        ------------------------------------------------
        -- TEST 3: WRONG CODE
        ------------------------------------------------

        report "TEST 3: Entering wrong code";

        enter_digit("0001");
        enter_digit("0010");
        enter_digit("0101");
        enter_digit("0100");

        wait for 50 ns;

        assert led = "01"
            report "ERROR: Wrong code unlocked the lock"
            severity error;

        report "PASS: Wrong code kept the lock locked";


        ------------------------------------------------
        -- TEST 4: RESET
        ------------------------------------------------

        report "TEST 4: Reset";

        reset <= '1';

        wait for 100 ns;

        reset <= '0';

        wait for 100 ns;

        assert led = "01"
            report "ERROR: Reset did not lock the lock"
            severity error;

        report "PASS: Reset locked the lock";


        ------------------------------------------------
        -- END
        ------------------------------------------------

        report "ALL TESTS COMPLETED SUCCESSFULLY";

        wait;

    end process;

end sim;
