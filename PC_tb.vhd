-- =============================================================
-- Testbench : PC_tb
-- Verifica el comportamiento del Program Counter:
--   1. Reset síncrono → PC debe quedar en 0x00000000
--   2. Carga normal   → PC captura next_pc en cada ciclo
--   3. Re-reset       → PC vuelve a 0 desde valor distinto
-- Simulación recomendada: 100 ns
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity PC_tb is
end entity PC_tb;

architecture sim of PC_tb is

    -- DUT signals
    signal clk     : std_logic := '0';
    signal reset   : std_logic := '0';
    signal next_pc : std_logic_vector(31 downto 0) := (others => '0');
    signal pc_out  : std_logic_vector(31 downto 0);

    constant T : time := 10 ns; -- Periodo de reloj

begin

    -- Instancia del DUT
    uut : entity work.PC
        port map (
            clk     => clk,
            reset   => reset,
            next_pc => next_pc,
            pc_out  => pc_out
        );

    -- Generador de reloj (50 MHz)
    clk <= not clk after T / 2;

    -- Proceso de estímulos
    stim : process
    begin
        -- ---- Test 1: Reset síncrono ----
        reset   <= '1';
        next_pc <= x"DEADBEEF";
        wait until rising_edge(clk); wait for 1 ns;
        assert pc_out = x"00000000"
            report "FALLO T1: PC debería ser 0x00000000 tras reset"
            severity error;

        -- ---- Test 2: Carga de valores consecutivos ----
        reset   <= '0';
        next_pc <= x"00000004";
        wait until rising_edge(clk); wait for 1 ns;
        assert pc_out = x"00000004"
            report "FALLO T2a: PC debería ser 0x00000004"
            severity error;

        next_pc <= x"00000008";
        wait until rising_edge(clk); wait for 1 ns;
        assert pc_out = x"00000008"
            report "FALLO T2b: PC debería ser 0x00000008"
            severity error;

        next_pc <= x"0000000C";
        wait until rising_edge(clk); wait for 1 ns;
        assert pc_out = x"0000000C"
            report "FALLO T2c: PC debería ser 0x0000000C"
            severity error;

        -- ---- Test 3: Re-reset desde valor distinto ----
        reset   <= '1';
        next_pc <= x"FFFFFFFF";
        wait until rising_edge(clk); wait for 1 ns;
        assert pc_out = x"00000000"
            report "FALLO T3: Re-reset no puso PC en 0"
            severity error;

        report "PC_tb: TODAS LAS PRUEBAS PASARON" severity note;
        wait;
    end process stim;

end architecture sim;
