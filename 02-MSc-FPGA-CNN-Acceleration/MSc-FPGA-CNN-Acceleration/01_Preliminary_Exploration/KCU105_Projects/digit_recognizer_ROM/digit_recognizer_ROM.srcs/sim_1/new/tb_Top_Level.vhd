library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_Top_Level is
end tb_Top_Level;

architecture behavior of tb_Top_Level is

    -- Signals to connect to DUT
    signal clk         : std_logic := '0';
    signal rst         : std_logic := '1';
    signal start       : std_logic := '0';
    signal done        : std_logic;
    signal best_digit  : integer range 0 to 9;

begin

    -- Instantiate the DUT
    DUT: entity work.Top_Level
        port map (
            clk        => clk,
            rst        => rst,
            start      => start,
            done       => done,
            best_digit => best_digit
        );

    -- Clock generation: 100 MHz
    clk_process : process
    begin
        while True loop
            clk <= '0';
            wait for 5 ns;
            clk <= '1';
            wait for 5 ns;
        end loop;
    end process;

    -- Stimulus process
    stim_proc: process
    begin
        report "Simulation start" severity note;

        -- Apply reset
        rst <= '1';
        start <= '0';
        wait for 20 ns;

        rst <= '0';
        wait for 20 ns;

        -- Start classification
        report "Starting recognition" severity note;
        start <= '1';
        wait for 10 ns;
        start <= '0';

        -- Wait for DONE signal
        wait until done = '1';
        wait for 10 ns;

        -- Report the result
        report "Recognition complete!" severity note;
        report "Best matching digit is: " & integer'image(best_digit) severity note;

        wait;
    end process;

end behavior;
