library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity vga_address_gen is
    Port (
        clk_pixel     : in  std_logic; -- 25.175 MHz pixel clock
        rst           : in  std_logic;
        
        hsync         : out std_logic;
        vsync         : out std_logic;
        active_video  : out std_logic;
        
        pixel_x       : out std_logic_vector(9 downto 0);
        pixel_y       : out std_logic_vector(9 downto 0);
        pixel_addr    : out std_logic_vector(18 downto 0)  -- max 640*480 = 307200 = 19 bits
    );
end vga_address_gen;

architecture Behavioral of vga_address_gen is

    -- VGA 640x480 @60Hz Timing Parameters
    constant H_VISIBLE   : integer := 640;
    constant H_FRONT     : integer := 16;
    constant H_SYNC      : integer := 96;
    constant H_BACK      : integer := 48;
    constant H_TOTAL     : integer := H_VISIBLE + H_FRONT + H_SYNC + H_BACK;

    constant V_VISIBLE   : integer := 480;
    constant V_FRONT     : integer := 10;
    constant V_SYNC      : integer := 2;
    constant V_BACK      : integer := 33;
    constant V_TOTAL     : integer := V_VISIBLE + V_FRONT + V_SYNC + V_BACK;

    signal h_count : integer range 0 to H_TOTAL-1 := 0;
    signal v_count : integer range 0 to V_TOTAL-1 := 0;

    signal x       : integer range 0 to H_VISIBLE-1 := 0;
    signal y       : integer range 0 to V_VISIBLE-1 := 0;

begin

    process(clk_pixel)
    begin
        if rising_edge(clk_pixel) then
            if rst = '1' then
                h_count <= 0;
                v_count <= 0;
            else
                if h_count = H_TOTAL - 1 then
                    h_count <= 0;
                    if v_count = V_TOTAL - 1 then
                        v_count <= 0;
                    else
                        v_count <= v_count + 1;
                    end if;
                else
                    h_count <= h_count + 1;
                end if;
            end if;
        end if;
    end process;

    -- Generate visible pixel coordinates
    process(h_count, v_count)
    begin
        if (h_count < H_VISIBLE and v_count < V_VISIBLE) then
            x <= h_count;
            y <= v_count;
        else
            x <= 0;
            y <= 0;
        end if;
    end process;

    -- VGA sync signals
    hsync <= '0' when (h_count >= H_VISIBLE + H_FRONT and h_count < H_VISIBLE + H_FRONT + H_SYNC) else '1';
    vsync <= '0' when (v_count >= V_VISIBLE + V_FRONT and v_count < V_VISIBLE + V_FRONT + V_SYNC) else '1';

    -- Active video signal
    active_video <= '1' when (h_count < H_VISIBLE and v_count < V_VISIBLE) else '0';

    -- Output coordinates
    pixel_x <= std_logic_vector(to_unsigned(x, 10));
    pixel_y <= std_logic_vector(to_unsigned(y, 10));
    pixel_addr <= std_logic_vector(to_unsigned((y * H_VISIBLE) + x, 19));

end Behavioral;
