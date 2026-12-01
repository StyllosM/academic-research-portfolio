library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_cnn is
end tb_cnn;

architecture behavior of tb_cnn is

    signal clk : std_logic := '0';
    signal rst : std_logic := '1';
    signal start : std_logic := '0';
    signal done : std_logic;

begin

    DUT: entity work.cnn_top
        port map (
            clk => clk,
            rst => rst,
            start => start,
            done => done
        );

    clk_process :process
    begin
        while true loop
            clk <= '0';
            wait for 5 ns;
            clk <= '1';
            wait for 5 ns;
        end loop;
    end process;

    stim_proc: process
    begin
        wait for 20 ns;
        rst <= '0';
        wait for 20 ns;
        start <= '1';
        wait for 10 ns;
        start <= '0';

        wait until done = '1';
        wait;

    end process;

end behavior;
