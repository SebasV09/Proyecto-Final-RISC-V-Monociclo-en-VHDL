library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity BU_tb is
end entity BU_tb;

architecture sim of BU_tb is
    signal rs1          : std_logic_vector(31 downto 0) := (others => '0');
    signal rs2          : std_logic_vector(31 downto 0) := (others => '0');
    signal br_op        : std_logic_vector(2 downto 0) := (others => '0');
    signal br_en        : std_logic := '0';
    signal branch_taken : std_logic;
begin

    dut : entity work.BU
        port map (
            rs1          => rs1,
            rs2          => rs2,
            br_op        => br_op,
            br_en        => br_en,
            branch_taken => branch_taken
        );

    stimulus : process
    begin
        -- Test 1: No branch enable
        br_en <= '0';
        wait for 10 ns;
        assert branch_taken = '0' report "Error: branch_taken = 1 when br_en = 0" severity error;

        -- Test 2: Inconditional branch (ej JAL)
        -- Normalmente JAL asume que si br_en=1 y br_op=algo (ej 000), siempre salta.
        -- Depende del diseño de br_op. Asumamos que probar BEQ (000) es lo más estándar
        
        -- Test BEQ iguales
        br_en <= '1';
        br_op <= "000"; -- BEQ
        rs1 <= x"00000005";
        rs2 <= x"00000005";
        wait for 10 ns;
        assert branch_taken = '1' report "Error: BEQ failed (equal)" severity error;

        -- Test BEQ distintos
        rs2 <= x"0000000A";
        wait for 10 ns;
        assert branch_taken = '0' report "Error: BEQ failed (not equal)" severity error;

        report "BU_tb: Tests passed!" severity note;
        wait;
    end process;

end architecture sim;
