library ieee;
use ieee.std_logic_1164.all;

entity min_fsm is
  port (
    X, reset : in std_logic;
    clk      : in std_logic;
    Z1, Z2   : out std_logic
  );
end entity;
architecture rtl of min_fsm is
  type state_t is (A, B, C);
  signal state_reg, state_next : state_t := A;
begin
  process(clk, reset) begin if reset = '0' then
      state_reg <= A;
    elsif rising_edge(clk) then
      state_reg <= state_next;
    end if;
  end process;

  process(state_reg, X)
  begin
    state_next <= A;
    Z1 <= '0';
    Z2 <= '0';
    case state_reg is
      when A =>
        Z1 <= '0';
        if X = '0' then state_next <= A; Z2 <= '1';
        else state_next <= B; Z2 <= '0';
        end if;
      when B =>
        Z1 <= '1';
        if X = '0' then state_next <= A; Z2 <= '0';
        else state_next <= C; Z2 <= '1';
        end if;
      when C =>
        Z1 <= '1';
        if X = '0' then state_next <= B; Z2 <= '1';
        else state_next <= C; Z2 <= '0';
        end if;
    end case;
  end process;
end architecture;
