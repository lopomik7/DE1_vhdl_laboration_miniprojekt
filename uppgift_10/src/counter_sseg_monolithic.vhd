-- En enda entity: counter_sseg_monolithic.
--
-- En enda architecture.
--
-- Ingen separat counter, mux_31, dec_24 eller bcd_to_sseg.
--
-- Återanvänder den givna bin_to_bcd.vhd.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity counter_sseg_monolithic is
    port (
        clk     : in  std_logic;
        switch  : in  std_logic;
        reset   : in  std_logic;

        an      : out std_logic_vector(3 downto 0);
        sseg    : out std_logic_vector(6 downto 0);
        LEDs    : out std_logic_vector(7 downto 0)
    );
end entity counter_sseg_monolithic;


architecture behavioral of counter_sseg_monolithic is

    -- 30-bitars räknare
    signal counter_reg : unsigned(29 downto 0) := (others => '0');

    -- Binärt värde till BCD
    signal binary_value : unsigned(7 downto 0);

    -- BCD-siffror
    signal bcd0 : unsigned(3 downto 0);
    signal bcd1 : unsigned(3 downto 0);
    signal bcd2 : unsigned(3 downto 0);

    -- Multiplexerräknare
    constant DIVISOR : positive := 100000;

    signal divider : integer range 0 to DIVISOR - 1 := 0;

    -- Displayval
    signal select_reg : unsigned(1 downto 0) := "00";

    -- Vald BCD-siffra
    signal mux_bcd : std_logic_vector(3 downto 0);

begin

    --------------------------------------------------
    -- 30-bitars räknare
    --------------------------------------------------

    process(clk)
    begin
        if rising_edge(clk) then

            if reset = '1' then
                counter_reg <= (others => '0');

            elsif switch = '1' then
                counter_reg <= counter_reg + 1;

            else
                counter_reg <= counter_reg - 1;

            end if;

        end if;
    end process;


    --------------------------------------------------
    -- Binärt värde: åtta mest signifikanta bitarna
    --------------------------------------------------

    binary_value <= counter_reg(29 downto 22);


    --------------------------------------------------
    -- Binär till BCD (monolitisk double-dabble, inlinad)
    -- Kopian av bin_to_bcd-algoritmen ligger här direkt så att
    -- hela designen är en enda entity/architecture.
    --------------------------------------------------

    process(binary_value)
      variable work_value : unsigned(19 downto 0);
      variable nibble     : unsigned(3 downto 0);
      variable i, d       : natural;
      variable bcd_result : unsigned(11 downto 0);
    begin
      work_value := (others => '0');
      work_value(7 downto 0) := binary_value;
      for i in 0 to 7 loop
        for d in 0 to 2 loop
          nibble := work_value(8 + 4*d + 3 downto 8 + 4*d);
          if nibble >= 5 then
            work_value(8 + 4*d + 3 downto 8 + 4*d) := nibble + 3;
          end if;
        end loop;
        work_value := shift_left(work_value, 1);
      end loop;
      -- Efter arata skiften ligger BCD-vardet i bit 19..8.
      bcd_result := work_value(19 downto 8);
      bcd0 <= bcd_result(3 downto 0);
      bcd1 <= bcd_result(7 downto 4);
      bcd2 <= bcd_result(11 downto 8);
    end process;


    --------------------------------------------------
    -- Multiplexering av displayerna
    --------------------------------------------------

    process(clk)
    begin
        if rising_edge(clk) then

            if divider = DIVISOR - 1 then

                divider <= 0;

                if select_reg = "10" then
                    select_reg <= "00";
                else
                    select_reg <= select_reg + 1;
                end if;

            else
                divider <= divider + 1;
            end if;

        end if;
    end process;


    --------------------------------------------------
    -- Välj vilken BCD-siffra som ska visas
    --------------------------------------------------

    process(select_reg, bcd0, bcd1, bcd2)
    begin

        case select_reg is

            when "00" =>
                mux_bcd <= std_logic_vector(bcd0);

            when "01" =>
                mux_bcd <= std_logic_vector(bcd1);

            when "10" =>
                mux_bcd <= std_logic_vector(bcd2);

            when others =>
                mux_bcd <= "0000";

        end case;

    end process;


    --------------------------------------------------
    -- Dekoder: 2 till 4 (anoder)
    --------------------------------------------------

    process(select_reg)
    begin

        case select_reg is

            when "00" =>
                an <= "1110";

            when "01" =>
                an <= "1101";

            when "10" =>
                an <= "1011";

            when others =>
                an <= "1111";

        end case;

    end process;


    --------------------------------------------------
    -- BCD till 7-segments-display
    --------------------------------------------------

    process(mux_bcd)
    begin

        case mux_bcd is

            when "0000" => sseg <= "0000001";
            when "0001" => sseg <= "1001111";
            when "0010" => sseg <= "0010010";
            when "0011" => sseg <= "0000110";
            when "0100" => sseg <= "1001100";
            when "0101" => sseg <= "0100100";
            when "0110" => sseg <= "0100000";
            when "0111" => sseg <= "0001111";
            when "1000" => sseg <= "0000000";
            when "1001" => sseg <= "0000100";

            when others => sseg <= "1111111";

        end case;

    end process;


    --------------------------------------------------
    -- Lysdioder
    --------------------------------------------------

    LEDs <= std_logic_vector(counter_reg(29 downto 22));

end architecture behavioral;
