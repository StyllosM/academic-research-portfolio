library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity bram_image is
    Port (
        clk : in std_logic;
        addr : in integer range 0 to 63;
        dout : out std_logic_vector(7 downto 0)
    );
end bram_image;

architecture Behavioral of bram_image is
    type ram_type is array (0 to 63) of std_logic_vector(7 downto 0);
    signal RAM : ram_type := (
        others => (others => '0')
    );
begin
    process(clk)
    begin
        if rising_edge(clk) then
            dout <= RAM(addr);
        end if;
    end process;
end Behavioral;
