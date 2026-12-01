library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity btn2led is
  Port (
    btn : in  std_logic_vector(3 downto 0);
    led : out std_logic_vector(3 downto 0)
  );
end btn2led;

architecture Behavioral of btn2led is
begin
  led <= btn;  -- light up LEDs matching button state
end Behavioral;
