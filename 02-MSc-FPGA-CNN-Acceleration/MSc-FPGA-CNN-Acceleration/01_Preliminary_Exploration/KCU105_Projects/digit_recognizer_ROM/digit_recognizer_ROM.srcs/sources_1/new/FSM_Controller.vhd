library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FSM_Controller is
    Port (
        clk         : in  std_logic;
        rst         : in  std_logic;
        start       : in  std_logic;
        done        : out std_logic;
        row         : out integer range 0 to 27;
        col         : out integer range 0 to 27;
        template_sel: out integer range 0 to 9;
        enable_sad  : out std_logic;
        update_cmp  : out std_logic;
        clear_sum   : out std_logic
    );
end FSM_Controller;

architecture Behavioral of FSM_Controller is
    type state_type is (IDLE, PROCESS_PIXEL, NEXT_TEMPLATE, FINISH);
    signal state       : state_type := IDLE;
    signal current_row : integer range 0 to 27 := 0;
    signal current_col : integer range 0 to 27 := 0;
    signal template    : integer range 0 to 9 := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state <= IDLE;
                current_row <= 0;
                current_col <= 0;
                template <= 0;
                done <= '0';
                enable_sad <= '0';
                update_cmp <= '0';
                clear_sum <= '0';
            else
                -- Default outputs every cycle
                done <= '0';
                enable_sad <= '0';
                update_cmp <= '0';
                clear_sum <= '0';

                case state is
                    when IDLE =>
                        if start = '1' then
                            template <= 0;
                            current_row <= 0;
                            current_col <= 0;
                            state <= PROCESS_PIXEL;
                        end if;

                    when PROCESS_PIXEL =>
                        enable_sad <= '1';
                        if current_row = 27 and current_col = 27 then
                            current_row <= 0;
                            current_col <= 0;
                            state <= NEXT_TEMPLATE;
                        else
                            if current_col < 27 then
                                current_col <= current_col + 1;
                            else
                                current_col <= 0;
                                current_row <= current_row + 1;
                            end if;
                        end if;

                    when NEXT_TEMPLATE =>
                        update_cmp <= '1';
                        clear_sum  <= '1';
                        if template < 9 then
                            template <= template + 1;
                            state <= PROCESS_PIXEL;
                        else
                            state <= FINISH;
                        end if;

                    when FINISH =>
                        done <= '1';

                    when others =>
                        state <= IDLE;
                end case;
            end if;
        end if;
    end process;

    -- Output assignments
    row <= current_row;
    col <= current_col;
    template_sel <= template;
end Behavioral;
