library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- Synkronisering och avstudsning av en asynkron ingång.
-- Ingången måste ha varit oförändrad i STABLE_CYCLES klockcykler
-- innan den avstudsade utsignalen uppdateras.
entity debounce_fsmd is
    generic (
        STABLE_CYCLES : positive := 1_000_000
    );
    port (
        clk      : in  std_logic;
        signal_in : in  std_logic;
        signal_db : out std_logic
    );
end entity;

architecture rtl of debounce_fsmd is
    signal sync_meta : std_logic := '1';
    signal sync_in   : std_logic := '1';
    signal stable    : std_logic := '1';
    signal count     : natural range 0 to STABLE_CYCLES - 1 := 0;
begin
    -- Två vippor minskar risken för metastabilitet.
    process (clk)
    begin
        if rising_edge(clk) then
            sync_meta <= signal_in;
            sync_in   <= sync_meta;
        end if;
    end process;

    -- Avstudsnings-FSMD: räkna medan den synkroniserade nivån
    -- skiljer sig från den senast accepterade nivån.
    process (clk)
    begin
        if rising_edge(clk) then
            if sync_in = stable then
                count <= 0;
            elsif count = STABLE_CYCLES - 1 then
                stable <= sync_in;
                count  <= 0;
            else
                count <= count + 1;
            end if;
        end if;
    end process;

    signal_db <= stable;
end architecture;
