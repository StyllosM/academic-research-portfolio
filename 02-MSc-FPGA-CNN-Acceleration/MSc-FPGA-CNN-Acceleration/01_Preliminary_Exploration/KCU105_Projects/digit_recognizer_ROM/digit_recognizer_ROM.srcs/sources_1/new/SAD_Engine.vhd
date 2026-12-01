library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity SAD_Engine is
    Port (
        clk       : in  std_logic;
        rst       : in  std_logic;
        clear_sum : in  std_logic;
        enable    : in  std_logic;
        pixel_a   : in  std_logic;
        pixel_b   : in  std_logic;
        sum_out   : out unsigned(15 downto 0)
    );
end SAD_Engine;

architecture Behavioral of SAD_Engine is
    signal sum_reg : unsigned(15 downto 0) := (others => '0');
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' or clear_sum = '1' then
                sum_reg <= (others => '0');
            elsif enable = '1' then
                if pixel_a /= pixel_b then
                    sum_reg <= sum_reg + 1;
                end if;
            end if;
        end if;
    end process;
    sum_out <= sum_reg;
end Behavioral;
