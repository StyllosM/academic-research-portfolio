library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Comparator is
    Port (
        clk         : in  std_logic;
        rst         : in  std_logic;
        new_sad     : in  std_logic_vector(23 downto 0);
        new_label   : in  integer range 0 to 9;
        update      : in  std_logic;
        best_sad    : out std_logic_vector(23 downto 0);
        best_label  : out integer range 0 to 9
    );
end Comparator;

architecture Behavioral of Comparator is
    signal min_sad_reg : unsigned(23 downto 0) := (others => '1');
    signal label_reg : integer range 0 to 9 := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                min_sad_reg <= (others => '1');
                label_reg <= 0;
            elsif update = '1' then
                if unsigned(new_sad) < min_sad_reg then
                    min_sad_reg <= unsigned(new_sad);
                    label_reg <= new_label;
                end if;
            end if;
        end if;
    end process;

    best_sad <= std_logic_vector(min_sad_reg);
    best_label <= label_reg;
end Behavioral;
