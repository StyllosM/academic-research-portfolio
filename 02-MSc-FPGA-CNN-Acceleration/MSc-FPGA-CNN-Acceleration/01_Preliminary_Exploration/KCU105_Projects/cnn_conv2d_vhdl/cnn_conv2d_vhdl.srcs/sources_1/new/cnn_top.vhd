library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity cnn_top is
    Port (
        clk : in std_logic;
        rst : in std_logic;
        start : in std_logic;
        done : out std_logic
    );
end cnn_top;

architecture Structural of cnn_top is
    signal image_data : std_logic_vector(7 downto 0);
    signal image_addr : integer range 0 to 63;
    signal result_data : std_logic_vector(15 downto 0);
    signal result_addr : integer range 0 to 35;
    signal we_out : std_logic;

begin

    BRAM_IMG: entity work.bram_image
        port map (
            clk => clk,
            addr => image_addr,
            dout => image_data
        );

    BRAM_OUT: entity work.bram_output
        port map (
            clk => clk,
            addr => result_addr,
            din => result_data,
            we => we_out,
            dout => open
        );

    CONV: entity work.conv2d
        port map (
            clk => clk,
            rst => rst,
            start => start,
            done => done,
            image_data => image_data,
            image_addr => image_addr,
            result_data => result_data,
            result_addr => result_addr,
            we_out => we_out
        );

end Structural;
