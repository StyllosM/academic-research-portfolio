library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity SAD_Engine is
    Port (
        clk     : in  std_logic;
        rst     : in  std_logic;
        enable  : in  std_logic;
        pixel_a : in  std_logic_vector(7 downto 0);
        pixel_b : in  std_logic_vector(7 downto 0);
        sum_out : out std_logic_vector(23 downto 0)
    );
end SAD_Engine;

architecture Behavioral of SAD_Engine is
    signal sum_reg : unsigned(23 downto 0) := (others => '0');
begin
process(clk)
    variable diff : signed(8 downto 0);
    variable abs_diff : unsigned(8 downto 0);
begin
    if rising_edge(clk) then
        if rst = '1' then
            sum_reg <= (others => '0');
        elsif enable = '1' then
            -- Compute difference with sign extension
            diff := signed('0' & pixel_a) - signed('0' & pixel_b);
            -- Absolute value
            if diff < 0 then
                abs_diff := unsigned(-diff);
            else
                abs_diff := unsigned(diff);
            end if;
            -- Add to accumulator
            sum_reg <= sum_reg + resize(abs_diff, sum_reg'length);
        end if;
    end if;
end process;
    sum_out <= std_logic_vector(sum_reg);
end Behavioral;
