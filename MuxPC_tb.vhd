library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MuxPC_tb is
end entity MuxPC_tb;

architecture sim of MuxPC_tb is
    signal pc_plus4      : std_logic_vector(31 downto 0) := (others => '0');
    signal branch_target : std_logic_vector(31 downto 0) := (others => '0');
    signal branch_taken  : std_logic := '0';
    signal next_pc       : std_logic_vector(31 downto 0);
begin

    dut : entity work.MuxPC
        port map (
            pc_plus4      => pc_plus4,
            branch_target => branch_target,
            branch_taken  => branch_taken,
            next_pc       => next_pc
        );

    stimulus : process
    begin
        -- Test 1: branch_taken = '0'
        pc_plus4 <= x"00000004";
        branch_target <= x"00000010";
        branch_taken <= '0';
        wait for 10 ns;
        assert next_pc = x"00000004" report "Error: branch_taken = '0' failed" severity error;

        -- Test 2: branch_taken = '1'
        branch_taken <= '1';
        wait for 10 ns;
        assert next_pc = x"00000010" report "Error: branch_taken = '1' failed" severity error;

        report "MuxPC_tb: All tests passed!" severity note;
        wait;
    end process;

end architecture sim;
