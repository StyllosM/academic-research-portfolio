library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity i2c_master_bitbang is
    Port (
        clk        : in  std_logic;      -- 300 MHz
        rst        : in  std_logic;

        start      : in  std_logic;
        stop       : in  std_logic;
        send       : in  std_logic;
        data_in    : in  std_logic_vector(7 downto 0);
        busy       : out std_logic;
        done       : out std_logic;

        scl        : out std_logic;
        sda        : inout std_logic
    );
end i2c_master_bitbang;

architecture Behavioral of i2c_master_bitbang is

    type state_type is (IDLE, START_BIT, BIT_SEND, ACK_BIT, STOP_BIT);
    signal state    : state_type := IDLE;

    signal bit_cnt  : integer range 0 to 7 := 0;
    signal sda_out  : std_logic := '1';
    signal sda_dir  : std_logic := '0'; -- '1' = drive, '0' = release (input)
    signal scl_reg  : std_logic := '1';

    signal data_buf : std_logic_vector(7 downto 0);
    signal clk_div  : integer := 0;
    constant DIV_MAX : integer := 3000;  -- for ~100kHz I²C from 300MHz

    signal send_req : std_logic := '0';
    signal stop_req : std_logic := '0';

begin

    scl <= scl_reg;
    sda <= sda_out when sda_dir = '1' else 'Z';

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state    <= IDLE;
                scl_reg  <= '1';
                sda_out  <= '1';
                sda_dir  <= '0';
                done     <= '0';
                busy     <= '0';
                clk_div  <= 0;
                send_req <= '0';
                stop_req <= '0';
            else
                -- clock divider
                if clk_div < DIV_MAX then
                    clk_div <= clk_div + 1;
                else
                    clk_div <= 0;

                    case state is
                        when IDLE =>
                            done <= '0';
                            busy <= '0';
                            if start = '1' then
                                data_buf <= data_in;
                                send_req <= send;
                                stop_req <= stop;
                                state <= START_BIT;
                                busy  <= '1';
                            end if;

                        when START_BIT =>
                            sda_dir <= '1';
                            sda_out <= '1';
                            scl_reg <= '1';
                            sda_out <= '0';  -- START condition
                            state <= BIT_SEND;
                            bit_cnt <= 7;

                        when BIT_SEND =>
                            scl_reg <= '0';
                            sda_out <= data_buf(bit_cnt);
                            sda_dir <= '1';
                            scl_reg <= '1';
                            if bit_cnt = 0 then
                                state <= ACK_BIT;
                            else
                                bit_cnt <= bit_cnt - 1;
                            end if;

                        when ACK_BIT =>
                            scl_reg <= '0';
                            sda_dir <= '0';  -- release SDA to read ACK
                            scl_reg <= '1';
                            if stop_req = '1' then
                                state <= STOP_BIT;
                            else
                                state <= IDLE;
                                done  <= '1';
                                busy  <= '0';
                            end if;

                        when STOP_BIT =>
                            scl_reg <= '0';
                            sda_dir <= '1';
                            sda_out <= '0';
                            scl_reg <= '1';
                            sda_out <= '1';  -- STOP condition
                            state <= IDLE;
                            done  <= '1';
                            busy  <= '0';

                        when others =>
                            state <= IDLE;
                    end case;

                end if;
            end if;
        end if;
    end process;

end Behavioral;
