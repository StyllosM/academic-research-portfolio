library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Top_Level is
    Port (
        clk        : in  std_logic;
        rst        : in  std_logic;
        start      : in  std_logic;
        done       : out std_logic;
        best_digit : out integer range 0 to 9
    );
end Top_Level;

architecture Structural of Top_Level is

    -- FSM signals
    signal row_sig, col_sig : integer range 0 to 27;
    signal template_sel_sig : integer range 0 to 9;
    signal enable_sad_sig, update_cmp_sig : std_logic;
    signal clear_sum_sig : std_logic;

    -- ROM outputs
    signal input_row_data    : std_logic_vector(27 downto 0);
    signal template_row_data : std_logic_vector(27 downto 0);

    -- Pixel bits
    signal pixel_a, pixel_b : std_logic;

    -- SAD sum
    signal sum_sad : unsigned(15 downto 0);

    -- Comparator outputs
    signal best_sad_sig : unsigned(15 downto 0);
    signal best_label_sig : integer range 0 to 9;

begin

    -- FSM Controller
    FSM: entity work.FSM_Controller
        port map (
            clk         => clk,
            rst         => rst,
            start       => start,
            done        => done,
            row         => row_sig,
            col         => col_sig,
            template_sel=> template_sel_sig,
            enable_sad  => enable_sad_sig,
            update_cmp  => update_cmp_sig,
            clear_sum   => clear_sum_sig
        );

    -- Input Image ROM
    INPUT_ROM: entity work.Input_Image_ROM
        port map (
            row  => row_sig,
            dout => input_row_data
        );

    -- Templates ROM
    TEMPLATE_ROM: entity work.Templates_ROM
        port map (
            digit_sel => template_sel_sig,
            row       => row_sig,
            dout      => template_row_data
        );

    -- Pixel extract
    pixel_a <= input_row_data(col_sig);
    pixel_b <= template_row_data(col_sig);

    -- SAD Engine
    SAD: entity work.SAD_Engine
        port map (
            clk       => clk,
            rst       => rst,
            clear_sum => clear_sum_sig,
            enable    => enable_sad_sig,
            pixel_a   => pixel_a,
            pixel_b   => pixel_b,
            sum_out   => sum_sad
        );

    -- Comparator
    COMP: entity work.Comparator
        port map (
            clk        => clk,
            rst        => rst,
            new_sad    => sum_sad,
            new_label  => template_sel_sig,
            update     => update_cmp_sig,
            best_sad   => best_sad_sig,
            best_label => best_label_sig
        );

    -- Final output
    best_digit <= best_label_sig;

end Structural;
