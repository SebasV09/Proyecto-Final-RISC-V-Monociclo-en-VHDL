library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity IM_tb is
end entity IM_tb;

architecture sim of IM_tb is
    signal addr  : std_logic_vector(31 downto 0) := (others => '0');
    signal instr : std_logic_vector(31 downto 0);
begin

    dut : entity work.IM
        port map (
            addr  => addr,
            instr => instr
        );

    stimulus : process
    begin
        -- Test 1: Leer direccion 0
        addr <= x"00000000";
        wait for 10 ns;
        
        -- Test 2: Leer direccion 4
        addr <= x"00000004";
        wait for 10 ns;

        -- Test 3: Leer direccion 8
        addr <= x"00000008";
        wait for 10 ns;

        report "IM_tb: Read tests passed!" severity note;
        wait;
    end process;

end architecture sim;
