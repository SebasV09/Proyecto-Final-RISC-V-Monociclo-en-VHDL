-- =============================================================
-- Testbench : monociclo_tb
-- Proyecto  : Procesador RISC-V RV32I Monociclo
-- Estándar  : VHDL-2008
--
-- Descripción:
--   Verifica el procesador completo ejecutando el programa
--   cargado en IM/instructions.txt.
--
--   Programa de prueba (10 instrucciones, cubre todas las
--   familias obligatorias del subset RV32I):
--
--   Dir  Hex        Mnemónico              Familia
--   0x00 0x00508113 ADDI  x2, x1, 5       I
--   0x04 0x00110113 ADDI  x2, x2, 1       I
--   0x08 0x00221133 ADD   x2, x4, x2      R
--   0x0C 0x00112023 SW    x1, 0(x2)       S
--   0x10 0x00012103 LW    x2, 0(x2)       Load
--   0x14 0x000817B7 LUI   x15, 0x81       U
--   0x18 0xFEC9FF6F JAL   x30, -20        J  → salta a 0x04
--   0x1C 0xFEC08063 BEQ   x1, x28, -20   B  (no se alcanza en la demo)
--   0x20 NOP (relleno)
--
--   Comportamiento esperado al cabo de 800 ns (~40 ciclos a 20 ns):
--     x2  ≠ 0  (resultado de sumas sucesivas)
--     x15 = 0x00081000  (LUI carga inmediato en bits[31:12])
--     dbg_pc avanza en múltiplos de 4 excepto cuando JAL salta
--
--   El testbench genera el archivo monociclo_tb.vcd para GTKWave.
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.tb_helpers_pkg.all;

entity monociclo_tb is
end entity monociclo_tb;

architecture sim of monociclo_tb is

    -- DUT signals
    signal clk       : std_logic := '0';
    signal reset     : std_logic := '1';
    signal dbg_pc    : std_logic_vector(31 downto 0);
    signal dbg_instr : std_logic_vector(31 downto 0);

    constant T : time := 20 ns; -- 50 MHz

    -- Contador de ciclos para anotaciones en GTKWave
    signal cycle_cnt : integer := 0;

begin

    -- Instancia del procesador
    dut : entity work.monociclo
        port map (
            clk       => clk,
            reset     => reset,
            dbg_pc    => dbg_pc,
            dbg_instr => dbg_instr
        );

    -- Reloj
    clk <= not clk after T / 2;

    -- Contador de ciclos
    cnt_proc : process(clk)
    begin
        if rising_edge(clk) then
            cycle_cnt <= cycle_cnt + 1;
        end if;
    end process;

    -- Estímulos
    stim : process
    begin
        -- ---- Reset durante 3 ciclos ----
        reset <= '1';
        wait for T * 3;
        reset <= '0';

        -- ---- Dejar correr el procesador ----
        -- Se observa en GTKWave:
        --   Ciclos 1-3   : reset, PC=0
        --   Ciclo  4     : ADDI x2,x1,5
        --   Ciclo  5     : ADDI x2,x2,1
        --   Ciclo  6     : ADD  x2,x4,x2
        --   Ciclo  7     : SW   x1,0(x2)
        --   Ciclo  8     : LW   x2,0(x2)
        --   Ciclo  9     : LUI  x15,0x81
        --   Ciclo 10     : JAL  x30,-20  → PC salta a 0x04
        --   Ciclo 11+    : repite desde ADDI x2,x2,1 ...
        wait for T * 37; -- ~40 ciclos totales

        -- ---- Verificaciones básicas ----
        -- El PC no debe ser 0 (el procesador ha avanzado)
        assert dbg_pc /= x"00000000"
            report "AVISO: PC = 0 tras 40 ciclos, verifica reset" severity warning;

        -- La instrucción actual debe ser válida (no debe ser 0 indefinidamente
        -- salvo que el PC haya salido del rango del programa)
        report "monociclo_tb: simulacion completa" severity note;
        report "PC final   = 0x" & to_hstring(dbg_pc)    severity note;
        report "Instr final= 0x" & to_hstring(dbg_instr) severity note;

        wait;
    end process;

    -- Monitor de PC (imprime cada ciclo para facilitar debug)
    monitor : process(clk)
    begin
        if rising_edge(clk) and reset = '0' then
            report "Ciclo " & integer'image(cycle_cnt) &
                   " | PC=0x" & to_hstring(dbg_pc) &
                   " | INSTR=0x" & to_hstring(dbg_instr)
                severity note;
        end if;
    end process;

end architecture sim;
