library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity IU_tb is
end entity IU_tb;

architecture sim of IU_tb is
    signal instr   : std_logic_vector(31 downto 0) := (others => '0');
    signal imm_sel : std_logic_vector(2 downto 0) := (others => '0');
    signal imm_out : std_logic_vector(31 downto 0);
begin

    dut : entity work.IU
        port map (
            instr   => instr,
            imm_sel => imm_sel,
            imm_out => imm_out
        );

    stimulus : process
    begin
        -- Test 1: I-Type (addi x1, x2, -1 -> imm = -1 = 0xFFFFFFFF)
        -- instr[31:20] = 0xFFF
        instr <= x"FFF10093";
        imm_sel <= "000"; -- Suponiendo "000" es I-Type (basado en convención normal)
        wait for 10 ns;
        assert imm_out = x"FFFFFFFF" report "Error: I-type extension failed" severity error;

        -- Test 2: U-Type (lui x1, 0x12345 -> imm = 0x12345000)
        instr <= x"123450B7";
        imm_sel <= "011"; -- Suponiendo "011" es U-Type
        wait for 10 ns;
        assert imm_out = x"12345000" report "Error: U-type extension failed" severity error;

        report "IU_tb: Tests passed!" severity note;
        wait;
    end process;

end architecture sim;
