library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RU_tb is
end entity RU_tb;

architecture sim of RU_tb is
    signal clk     : std_logic := '0';
    signal rs1     : std_logic_vector(4 downto 0) := (others => '0');
    signal rs2     : std_logic_vector(4 downto 0) := (others => '0');
    signal rd      : std_logic_vector(4 downto 0) := (others => '0');
    signal wr_en   : std_logic := '0';
    signal wr_data : std_logic_vector(31 downto 0) := (others => '0');
    signal r1_data : std_logic_vector(31 downto 0);
    signal r2_data : std_logic_vector(31 downto 0);

    constant clk_period : time := 10 ns;
begin

    dut : entity work.RU
        port map (
            clk     => clk,
            rs1     => rs1,
            rs2     => rs2,
            rd      => rd,
            wr_en   => wr_en,
            wr_data => wr_data,
            r1_data => r1_data,
            r2_data => r2_data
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

        -- Test 1: Escritura en x0 debe fallar / ignorarse (siempre es 0)
        wr_en <= '1';
        rd <= "00000";
        wr_data <= x"FFFFFFFF";
        wait for clk_period;
        
        wr_en <= '0';
        rs1 <= "00000";
        wait for 1 ns;
        assert r1_data = x"00000000" report "Error: x0 no es 0" severity error;

        -- Test 2: Escritura en x1
        wr_en <= '1';
        rd <= "00001";
        wr_data <= x"A5A5A5A5";
        wait for clk_period;
        
        -- Test 3: Lectura asincrona x1
        wr_en <= '0';
        rs1 <= "00001";
        wait for 1 ns;
        assert r1_data = x"A5A5A5A5" report "Error: x1 no tiene el valor correcto" severity error;

        report "RU_tb: All tests passed!" severity note;
        std.env.stop;
    end process;

end architecture sim;
