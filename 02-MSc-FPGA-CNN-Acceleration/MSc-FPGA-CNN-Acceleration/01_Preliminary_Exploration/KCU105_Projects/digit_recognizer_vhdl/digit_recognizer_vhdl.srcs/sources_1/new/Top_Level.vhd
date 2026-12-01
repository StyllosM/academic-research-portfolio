library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Top_Level is
    Port (
        clk   : in  std_logic;
        rst   : in  std_logic;
        start : in  std_logic;
        done  : out std_logic;
        best_digit : out integer range 0 to 9
    );
end Top_Level;

architecture Structural of Top_Level is
    signal addr_img, addr_temp : integer range 0 to 783;
    signal template_sel : integer range 0 to 9;
    signal enable_sad, update_cmp : std_logic;
    signal pixel_a, pixel_b : std_logic_vector(7 downto 0);
    signal sum_sad : std_logic_vector(23 downto 0);
    signal best_sad_sig : std_logic_vector(23 downto 0);
    signal best_label_sig : integer range 0 to 9;
begin

    FSM : entity work.FSM_Controller
        port map (
            clk => clk,
            rst => rst,
            start => start,
            done => done,
            addr_img => addr_img,
            addr_temp => addr_temp,
            template_sel => template_sel,
            enable_sad => enable_sad,
            update_cmp => update_cmp
        );

    INPUT_BRAM : entity work.BRAM_A
        port map (
            clk => clk,
            addr => addr_img,
            dout => pixel_a
        );

    TEMPLATE_BRAM : entity work.BRAM_B
        port map (
            clk => clk,
            template_sel => template_sel,
            addr => addr_temp,
            dout => pixel_b
        );

    SAD : entity work.SAD_Engine
        port map (
            clk => clk,
            rst => rst,
            enable => enable_sad,
            pixel_a => pixel_a,
            pixel_b => pixel_b,
            sum_out => sum_sad
        );

    COMP : entity work.Comparator
        port map (
            clk => clk,
            rst => rst,
            new_sad => sum_sad,
            new_label => template_sel,
            update => update_cmp,
            best_sad => best_sad_sig,
            best_label => best_label_sig
        );

    best_digit <= best_label_sig;

end Structural;
