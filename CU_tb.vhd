library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity CU_tb is
end entity CU_tb;

architecture sim of CU_tb is
    signal instr     : std_logic_vector(31 downto 0) := (others => '0');
    signal RUWr      : std_logic;
    signal ALUSrc    : std_logic;
    signal ALUOp     : std_logic_vector(3 downto 0);
    signal BrOp      : std_logic_vector(2 downto 0);
    signal BrEn      : std_logic;
    signal DmWr      : std_logic;
    signal DmCtrl    : std_logic_vector(2 downto 0);
    signal RUDataSrc : std_logic_vector(1 downto 0);
    signal ImmSel    : std_logic_vector(2 downto 0);
begin

    dut : entity work.CU
        port map (
            instr     => instr,
            RUWr      => RUWr,
            ALUSrc    => ALUSrc,
            ALUOp     => ALUOp,
            BrOp      => BrOp,
            BrEn      => BrEn,
            DmWr      => DmWr,
            DmCtrl    => DmCtrl,
            RUDataSrc => RUDataSrc,
            ImmSel    => ImmSel
        );

    stimulus : process
    begin
        -- Test 1: Instruccion ADDI x1, x2, 5 (I-type, OP-IMM)
        instr <= x"00510093";
        wait for 10 ns;
        assert RUWr = '1' report "Error: ADDI RUWr should be 1" severity error;
        assert ALUSrc = '1' report "Error: ADDI ALUSrc should be 1" severity error;
        assert DmWr = '0' report "Error: ADDI DmWr should be 0" severity error;

        -- Test 2: Instruccion SW x1, 4(x2) (S-type, STORE)
        instr <= x"00112223";
        wait for 10 ns;
        assert RUWr = '0' report "Error: SW RUWr should be 0" severity error;
        assert ALUSrc = '1' report "Error: SW ALUSrc should be 1" severity error;
        assert DmWr = '1' report "Error: SW DmWr should be 1" severity error;

        report "CU_tb: Tests passed!" severity note;
        wait;
    end process;

end architecture sim;
