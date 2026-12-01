library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity adv7511_config is
    Port (
        clk      : in  std_logic;  -- 300 MHz system clock
        rst      : in  std_logic;

        scl      : out std_logic;
        sda      : inout std_logic;

        done_led : out std_logic   -- Optional: HIGH when init is done
    );
end adv7511_config;

architecture Behavioral of adv7511_config is

    type reg_array is array (0 to 11) of std_logic_vector(15 downto 0);
    constant config_data : reg_array := (
        x"9843",  -- Reg 0x98 ← 0x03
        x"9AE0",  -- Reg 0x9A ← 0xE0
        x"9C30",  -- Reg 0x9C ← 0x30
        x"9D61",  -- Reg 0x9D ← 0x61
        x"A2A4",  -- Reg 0xA2 ← 0xA4
        x"A3A4",  -- Reg 0xA3 ← 0xA4
        x"E0D0",  -- Reg 0xE0 ← 0xD0
        x"F900",  -- Reg 0xF9 ← 0x00
        x"4110",  -- Reg 0x41 ← 0x10 (power up)
        x"1501",  -- Reg 0x15 ← 0x01 (input: RGB 444)
        x"1638",  -- Reg 0x16 ← 0x38 (output: RGB 444)
        x"4808"   -- Reg 0x48 ← 0x08 (disable audio)
    );

    signal current_index : integer range 0 to 11 := 0;
    signal init_done     : std_logic := '0';

    -- I²C master control
    signal start, stop, send, busy, done : std_logic;
    signal byte  : std_logic_vector(7 downto 0);
    signal phase : integer range 0 to 2 := 0;

    component i2c_master_bitbang
        Port (
            clk      : in  std_logic;
            rst      : in  std_logic;
            start    : in  std_logic;
            stop     : in  std_logic;
            send     : in  std_logic;
            data_in  : in  std_logic_vector(7 downto 0);
            busy     : out std_logic;
            done     : out std_logic;
            scl      : out std_logic;
            sda      : inout std_logic
        );
    end component;

begin

    -- Drive optional done LED
    done_led <= init_done;

    -- Instantiate I²C master
    i2c_inst : i2c_master_bitbang
        port map (
            clk      => clk,
            rst      => rst,
            start    => start,
            stop     => stop,
            send     => send,
            data_in  => byte,
            busy     => busy,
            done     => done,
            scl      => scl,
            sda      => sda
        );

    -- FSM to send (addr, data) over I²C
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                current_index <= 0;
                phase <= 0;
                init_done <= '0';
                start <= '0';
                stop  <= '0';
                send  <= '0';
            elsif init_done = '0' and busy = '0' then
                start <= '0'; stop <= '0'; send <= '0';
                case phase is
                    when 0 =>  -- Send device write address 0x72
                        byte  <= x"72";
                        start <= '1';
                        send  <= '1';
                        phase <= 1;
                    when 1 =>  -- Send register address
                        byte  <= config_data(current_index)(15 downto 8);
                        send  <= '1';
                        phase <= 2;
                    when 2 =>  -- Send data, then increment or finish
                        byte  <= config_data(current_index)(7 downto 0);
                        send  <= '1';
                        stop  <= '1';
                        if current_index = 11 then
                            init_done <= '1';
                        else
                            current_index <= current_index + 1;
                        end if;
                        phase <= 0;
                    when others =>
                        phase <= 0;
                end case;
            end if;
        end if;
    end process;

end Behavioral;
