library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FSM_Controller is
    Port (
        clk       : in  std_logic;
        rst       : in  std_logic;
        start     : in  std_logic;
        done      : out std_logic;
        addr_img  : out integer range 0 to 783;
        addr_temp : out integer range 0 to 783;
        template_sel : out integer range 0 to 9;
        enable_sad : out std_logic;
        update_cmp : out std_logic
    );
end FSM_Controller;

architecture Behavioral of FSM_Controller is
    type state_type is (IDLE, PROCESS_TEMPLATE, UPDATE, NEXT_TEMPLATE, FINISH);
    signal state : state_type := IDLE;
    signal pixel_count : integer range 0 to 783 := 0;
    signal template_count : integer range 0 to 9 := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state <= IDLE;
                done <= '0';
                pixel_count <= 0;
                template_count <= 0;
            else
                case state is
                    when IDLE =>
                        if start = '1' then
                            template_count <= 0;
                            pixel_count <= 0;
                            done <= '0';
                            state <= PROCESS_TEMPLATE;
                        end if;

                    when PROCESS_TEMPLATE =>
                        enable_sad <= '1';
                        addr_img <= pixel_count;
                        addr_temp <= pixel_count;
                        template_sel <= template_count;
                        if pixel_count = 783 then
                            enable_sad <= '0';
                            state <= UPDATE;
                        else
                            pixel_count <= pixel_count + 1;
                        end if;

                    when UPDATE =>
                        update_cmp <= '1';
                        pixel_count <= 0;
                        update_cmp <= '0';
                        if template_count = 9 then
                            state <= FINISH;
                        else
                            template_count <= template_count + 1;
                            state <= PROCESS_TEMPLATE;
                        end if;

                    when FINISH =>
                        done <= '1';
                        state <= IDLE;

                    when others =>
                        state <= IDLE;
                end case;
            end if;
        end if;
    end process;
end Behavioral;
