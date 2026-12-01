library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity bram_output is
    Port (
        clk : in std_logic;
        addr : in integer range 0 to 35;
        din  : in std_logic_vector(15 downto 0);
        we   : in std_logic;
        dout : out std_logic_vector(15 downto 0)
    );
end bram_output;

architecture Behavioral of bram_output is
    type ram_type is array (0 to 35) of std_logic_vector(15 downto 0);
    signal RAM : ram_type := (others => (others => '0'));
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if we = '1' then
                RAM(addr) <= din;
            end if;
            dout <= RAM(addr);
        end if;
    end process;
end Behavioral;
