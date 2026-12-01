library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity conv2d is
    Port (
        clk      : in  std_logic;
        rst      : in  std_logic;
        start    : in  std_logic;
        done     : out std_logic;
        -- BRAM interfaces
        image_data : in  std_logic_vector(7 downto 0);
        image_addr : out integer range 0 to 63;
        result_data : out std_logic_vector(15 downto 0);
        result_addr : out integer range 0 to 35;
        we_out    : out std_logic
    );
end conv2d;

architecture Behavioral of conv2d is

    type kernel_array is array (0 to 8) of integer;
    constant KERNEL : kernel_array := (1, 0, -1, 2, 0, -2, 1, 0, -1);

    signal state : integer := 0;
    signal row, col : integer := 0;
    signal sum : integer := 0;

begin

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state <= 0;
                done <= '0';
            elsif start = '1' then
                case state is
                    when 0 =>
                        -- Load pixels and compute convolution
                        sum <= 0;
                        for i in 0 to 2 loop
                            for j in 0 to 2 loop
                                image_addr <= (row+i)*8 + (col+j);
                                sum <= sum + KERNEL(i*3+j) * to_integer(unsigned(image_data));
                            end loop;
                        end loop;
                        -- ReLU
                        if sum < 0 then
                            sum <= 0;
                        end if;
                        state <= 1;
                    when 1 =>
                        -- Write result
                        result_addr <= row*6 + col;
                        result_data <= std_logic_vector(to_unsigned(sum,16));
                        we_out <= '1';
                        -- Move to next window
                        if col < 5 then
                            col <= col + 1;
                        elsif row < 5 then
                            col <= 0;
                            row <= row + 1;
                        else
                            done <= '1';
                        end if;
                        state <= 0;
                    when others =>
                        state <= 0;
                end case;
            end if;
        end if;
    end process;

end Behavioral;
