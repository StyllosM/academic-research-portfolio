library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity top_hdmi_image is
    Port (
        clk_pixel    : in  std_logic;
        rst          : in  std_logic;

        -- HDMI outputs
        hdmi_d       : out std_logic_vector(15 downto 0);
        hdmi_hsync   : out std_logic;
        hdmi_vsync   : out std_logic;
        hdmi_de      : out std_logic;
        hdmi_clk     : out std_logic;

        -- I2C for ADV7511
        scl_i2c      : out std_logic;
        sda_i2c      : inout std_logic;

        -- Debug LED
        done_led     : out std_logic
    );
end top_hdmi_image;

architecture Behavioral of top_hdmi_image is

    -- VGA timing and BRAM signals
    signal hsync        : std_logic;
    signal vsync        : std_logic;
    signal active_video : std_logic;
    signal pixel_x      : std_logic_vector(9 downto 0);
    signal pixel_y      : std_logic_vector(9 downto 0);
    signal pixel_addr   : std_logic_vector(18 downto 0);
    signal pixel_data   : std_logic_vector(23 downto 0);
    signal pixel_data_565 : std_logic_vector(15 downto 0);

    -- I2C
    signal scl_i2c_int     : std_logic;
    signal sda_i2c_int     : std_logic;

    -- Debug/checksum logic
    signal checksum        : unsigned(31 downto 0) := (others => '0');
    signal pixel_counter   : unsigned(18 downto 0) := (others => '0');
    signal image_loaded    : std_logic := '0';

    -- Component declarations
    component blk_mem_gen_0
        Port (
            clka   : in  std_logic;
            ena    : in  std_logic;
            wea    : in  std_logic_vector(0 downto 0);
            addra  : in  std_logic_vector(18 downto 0);
            dina   : in  std_logic_vector(23 downto 0);
            douta  : out std_logic_vector(23 downto 0)
        );
    end component;

    component vga_address_gen
        Port (
            clk_pixel    : in  std_logic;
            rst          : in  std_logic;
            hsync        : out std_logic;
            vsync        : out std_logic;
            active_video : out std_logic;
            pixel_x      : out std_logic_vector(9 downto 0);
            pixel_y      : out std_logic_vector(9 downto 0);
            pixel_addr   : out std_logic_vector(18 downto 0)
        );
    end component;

    component ila_0
        port (
            clk    : in std_logic;
            probe0 : in std_logic_vector(31 downto 0)
        );
    end component;

begin

    -- VGA Address Generator
    vga_gen_inst : vga_address_gen
        port map (
            clk_pixel    => clk_pixel,
            rst          => rst,
            hsync        => hsync,
            vsync        => vsync,
            active_video => active_video,
            pixel_x      => pixel_x,
            pixel_y      => pixel_y,
            pixel_addr   => pixel_addr
        );

    -- Image ROM
    image_rom_inst : blk_mem_gen_0
        port map (
            clka   => clk_pixel,
            ena    => '1',
            wea    => "0",
            addra  => pixel_addr,
            dina   => (others => '0'),
            douta  => pixel_data
        );

    -- Convert RGB888 to RGB565
    pixel_data_565 <=
        pixel_data(23 downto 19) &  -- Red
        pixel_data(15 downto 10) &  -- Green
        pixel_data(7 downto 3);     -- Blue

    -- HDMI Output Driver
    hdmi_out_inst : entity work.hdmi_output
        port map (
            clk_pixel    => clk_pixel,
            rst          => rst,
            hsync        => hsync,
            vsync        => vsync,
            de           => active_video,
            pixel_addr   => pixel_addr,
            pixel_data   => pixel_data_565,
            hdmi_hsync   => hdmi_hsync,
            hdmi_vsync   => hdmi_vsync,
            hdmi_de      => hdmi_de,
            hdmi_d       => hdmi_d,
            hdmi_clk     => hdmi_clk
        );

    -- ADV7511 I²C Config FSM
    adv7511_inst : entity work.adv7511_config
        port map (
            clk      => clk_pixel,
            rst      => rst,
            scl      => scl_i2c_int,
            sda      => sda_i2c_int,
            done_led => open
        );

    scl_i2c <= scl_i2c_int;
    sda_i2c <= sda_i2c_int;

    -- Accumulate checksum from image data
    process(clk_pixel)
    begin
        if rising_edge(clk_pixel) then
            if rst = '1' then
                checksum      <= (others => '0');
                pixel_counter <= (others => '0');
                image_loaded  <= '0';
            elsif active_video = '1' then
                checksum <= checksum + resize(unsigned(pixel_data_565), 32);
                pixel_counter <= pixel_counter + 1;

                if pixel_counter = to_unsigned(307199, 19) then
                    image_loaded <= '1';
                end if;
            end if;
        end if;
    end process;

    -- LED lights when image is loaded
    done_led <= image_loaded;

    -- ILA Debug Connection
    ila_debug : ila_0
        port map (
            clk    => clk_pixel,
            probe0 => std_logic_vector(checksum)
        );

end Behavioral;
