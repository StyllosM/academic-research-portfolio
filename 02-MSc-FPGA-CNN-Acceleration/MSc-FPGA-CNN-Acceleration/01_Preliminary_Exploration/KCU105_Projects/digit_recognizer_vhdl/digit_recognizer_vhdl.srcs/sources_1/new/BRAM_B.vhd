library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity BRAM_B is
    Port (
        clk    : in  std_logic;
        template_sel : in integer range 0 to 9;
        addr   : in  integer range 0 to 783;
        dout   : out std_logic_vector(7 downto 0)
    );
end BRAM_B;

architecture Behavioral of BRAM_B is
    type template_array is array (0 to 9, 0 to 783) of std_logic_vector(7 downto 0);
    signal TEMPLATES : template_array := (others => (others => (others => '0')));
begin
    process(clk)
    begin
        if rising_edge(clk) then
            dout <= TEMPLATES(template_sel, addr);
        end if;
    end process;
end Behavioral;
