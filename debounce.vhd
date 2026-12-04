architecture imp_f_smd_arch of debounce is

    constant N : integer := 21;
    -- Filter of 2^N * 20 ns = approximately 40 ms

    type state_type is (zero, wait0, one, wait1);

    signal state_reg, state_next : state_type;
    signal q_reg, q_next : unsigned(N-1 downto 0);

begin

    -- Data registers
    process(clk, reset)
    begin
        if reset = '1' then
            state_reg <= zero;
            q_reg <= (others => '0');

        elsif (clk'event and clk = '1') then
            state_reg <= state_next;
            q_reg <= q_next;
        end if;
    end process;


    -- Next-state logic and datapath functional units
    process(state_reg, q_reg, sw)
    begin
        state_next <= state_reg;
        q_next <= q_reg;
        db_tick <= '0';

        case state_reg is

            when zero =>
                db_level <= '0';

                if (sw = '1') then
                    state_next <= wait1;
                    q_next <= (others => '1');
                end if;


            when wait1 =>
                db_level <= '0';

                if (sw = '1') then
                    q_next <= q_reg - 1;

                    if (q_reg = 0) then
                        state_next <= one;
                        db_tick <= '1';
                    end if;

                else
                    state_next <= zero;
                end if;


            when one =>
                db_level <= '1';

                if (sw = '0') then
                    state_next <= wait0;
                    q_next <= (others => '1');
                end if;


            when wait0 =>
                db_level <= '1';

                if (sw = '0') then
                    q_next <= q_reg - 1;

                    if (q_reg = 0) then
                        state_next <= zero;
                        db_tick <= '1';
                    end if;

                else
                    state_next <= one;
                end if;

        end case;
    end process;

end imp_f_smd_arch;
