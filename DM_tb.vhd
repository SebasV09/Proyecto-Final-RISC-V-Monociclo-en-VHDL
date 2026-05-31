library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity DM_tb is
end entity DM_tb;

architecture sim of DM_tb is
    signal clk     : std_logic := '0';
    signal addr    : std_logic_vector(31 downto 0) := (others => '0');
    signal wr_data : std_logic_vector(31 downto 0) := (others => '0');
    signal dm_wr   : std_logic := '0';
    signal dm_ctrl : std_logic_vector(2 downto 0) := (others => '0');
    signal rd_data : std_logic_vector(31 downto 0);

    constant clk_period : time := 10 ns;
begin

    dut : entity work.DM
        port map (
            clk     => clk,
            addr    => addr,
            wr_data => wr_data,
            dm_wr   => dm_wr,
            dm_ctrl => dm_ctrl,
            rd_data => rd_data
        );

    clk_process : process
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;

    stimulus : process
    begin
        wait for clk_period;

        -- Test 1: Escribir Word (SW)
        dm_wr <= '1';
        dm_ctrl <= "010"; -- Word
        addr <= x"00000004";
        wr_data <= x"AABBCCDD";
        wait for clk_period;
        
        -- Test 2: Leer Word (LW)
        dm_wr <= '0';
        wait for 1 ns;
        assert rd_data = x"AABBCCDD" report "Error: LW failed" severity error;

        report "DM_tb: Tests passed!" severity note;
        std.env.stop;
    end process;

end architecture sim;
