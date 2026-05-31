library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ALU_tb is
end entity ALU_tb;

architecture sim of ALU_tb is
    signal op_a   : std_logic_vector(31 downto 0) := (others => '0');
    signal op_b   : std_logic_vector(31 downto 0) := (others => '0');
    signal alu_op : std_logic_vector(3 downto 0) := (others => '0');
    signal result : std_logic_vector(31 downto 0);
begin

    dut : entity work.ALU
        port map (
            op_a   => op_a,
            op_b   => op_b,
            alu_op => alu_op,
            result => result
        );

    stimulus : process
    begin
        -- Test 1: ADD (alu_op = "0000" convencionalmente)
        op_a <= x"00000005";
        op_b <= x"0000000A";
        alu_op <= "0000";
        wait for 10 ns;
        assert result = x"0000000F" report "Error: ADD failed" severity error;

        -- Test 2: SUB (alu_op = "0001")
        op_a <= x"0000000A";
        op_b <= x"00000005";
        alu_op <= "0001";
        wait for 10 ns;
        assert result = x"00000005" report "Error: SUB failed" severity error;

        -- Test 3: AND (alu_op = "0010")
        op_a <= x"FFFF0000";
        op_b <= x"00FFFF00";
        alu_op <= "0010";
        wait for 10 ns;
        assert result = x"00FF0000" report "Error: AND failed" severity error;

        report "ALU_tb: Tests passed!" severity note;
        wait;
    end process;

end architecture sim;
