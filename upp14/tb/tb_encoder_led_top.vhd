library ieee;
use ieee.std_logic_1164.all;

entity tb_encoder_led_top is
end entity;

architecture sim of tb_encoder_led_top is
    signal clk   : std_logic := '0';
    signal enc_A : std_logic := '1';
    signal enc_B : std_logic := '1';
    signal led   : std_logic_vector(15 downto 0);
begin
    clk <= not clk after 5 ns;

    dut : entity work.encoder_led_top
        generic map (DEBOUNCE_CYCLES => 4)
        port map (clk => clk, enc_A => enc_A, enc_B => enc_B, led => led);

    stimulus : process
        procedure wait_clocks(constant n : positive) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
            end loop;
            wait for 1 ns;
        end procedure;
    begin
        wait_clocks(5);
        assert led = x"8000" report "Startmonster ska lysa pa LD15" severity error;

        -- A-ledande sekvens: A går låg->hög medan B är låg.
        -- Debounce kräver några stabila klockcykler.
        enc_B <= '0';
        enc_A <= '0'; wait_clocks(8);
        enc_A <= '1'; wait_clocks(8);
        assert led = x"4000" report "A-ledande tick ska flytta pricken mot LD0" severity error;

        -- B-ledande sekvens: A går låg->hög medan B är hög.
        enc_A <= '0'; wait_clocks(8);
        enc_B <= '1';
        enc_A <= '1'; wait_clocks(8);
        assert led = x"8000" report "B-ledande tick ska flytta pricken mot LD15" severity error;

        report "tb_encoder_led_top klar" severity note;
        wait;
    end process;
end architecture;
