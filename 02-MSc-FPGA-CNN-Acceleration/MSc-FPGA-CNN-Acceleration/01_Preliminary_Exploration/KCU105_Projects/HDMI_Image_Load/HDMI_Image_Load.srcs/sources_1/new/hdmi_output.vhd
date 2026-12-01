library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity hdmi_output is
    Port (
        clk_pixel    : in  std_logic;
        rst          : in  std_logic;
        hsync        : in  std_logic;
        vsync        : in  std_logic;
        de           : in  std_logic;
        pixel_addr   : in  std_logic_vector(18 downto 0);
        pixel_data   : in  std_logic_vector(15 downto 0);  -- RGB565
        hdmi_hsync   : out std_logic;
        hdmi_vsync   : out std_logic;
        hdmi_de      : out std_logic;
        hdmi_d       : out std_logic_vector(15 downto 0);
        hdmi_clk     : out std_logic
    );
end hdmi_output;

architecture Behavioral of hdmi_output is
begin

    process(clk_pixel)
    begin
        if rising_edge(clk_pixel) then
            if rst = '1' then
                hdmi_hsync <= '0';
                hdmi_vsync <= '0';
                hdmi_de    <= '0';
                hdmi_d     <= (others => '0');
            else
                hdmi_hsync <= hsync;
                hdmi_vsync <= vsync;
                hdmi_de    <= de;
                hdmi_d     <= pixel_data;  -- already RGB565
            end if;
        end if;
    end process;

    -- Directly forward pixel clock
    hdmi_clk <= clk_pixel;

end Behavioral;
