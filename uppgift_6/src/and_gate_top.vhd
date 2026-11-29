library ieee;
use ieee.std_logic_1164.all;

entity and_gate_top is
  port (
    SW : in  std_logic_vector(1 downto 0); -- SW(1)=SW1, SW(0)=SW0
    LD : out std_logic                    -- LD(0)=LD0
  );
end entity;

architecture rtl of and_gate_top is
begin
  LD <= SW(1) and SW(0);
end architecture;
