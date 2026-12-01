library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_Top_Level is
end tb_Top_Level;

architecture behavior of tb_Top_Level is

    -- Clock and Reset
    signal clk         : std_logic := '0';
    signal rst         : std_logic := '1';
    signal start       : std_logic := '0';
    signal done        : std_logic;
    signal best_digit  : integer range 0 to 9;

    -- For accessing internal memories
    signal addr_img    : integer range 0 to 783;
    signal addr_temp   : integer range 0 to 783;
    signal template_sel: integer range 0 to 9;

    -- DUT
    component Top_Level
        Port (
            clk        : in  std_logic;
            rst        : in  std_logic;
            start      : in  std_logic;
            done       : out std_logic;
            best_digit : out integer range 0 to 9
        );
    end component;

begin

    -- Instantiate DUT
    DUT: Top_Level
        port map (
            clk        => clk,
            rst        => rst,
            start      => start,
            done       => done,
            best_digit => best_digit
        );

    -- Clock generator
    clk_process :process
    begin
        while true loop
            clk <= '0';
            wait for 5 ns;
            clk <= '1';
            wait for 5 ns;
        end loop;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        -- Global reset
        wait for 20 ns;
        rst <= '0';
        wait for 20 ns;

        -- Load data
        report "Loading BRAMs...";
        -- Initialize BRAM_A and BRAM_B manually here if your RAMs have procedures
        -- For this simple template, let the RTL itself have the images hard-coded
        -- Or if you modeled RAM as signals in your VHDL, assign them here

        -- Start the detection
        report "Starting detection...";
        start <= '1';
        wait for 10 ns;
        start <= '0';

        -- Wait for DONE signal
        wait until done = '1';

        -- Report result
        report "Recognition DONE!";
        report "Best matching digit is: " & integer'image(best_digit);

        wait;
    end process;

end behavior;
