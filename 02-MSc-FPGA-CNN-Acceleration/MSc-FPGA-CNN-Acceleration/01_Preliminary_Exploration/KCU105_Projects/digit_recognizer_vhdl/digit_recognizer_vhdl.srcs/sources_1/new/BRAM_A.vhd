library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity BRAM_A is
    Port (
        clk  : in  std_logic;
        addr : in  integer range 0 to 783;
        dout : out std_logic_vector(7 downto 0)
    );
end BRAM_A;

architecture Behavioral of BRAM_A is
    type ram_type is array (0 to 783) of std_logic_vector(7 downto 0);
    signal RAM : ram_type := (others => (others => '0'));
begin
    process(clk)
    begin
        if rising_edge(clk) then
            dout <= RAM(addr);
        end if;
    end process;
end Behavioral;
