-- =============================================================
-- Testbench : monociclo_tb
-- Proyecto  : Procesador RISC-V RV32I Monociclo
-- Estándar  : VHDL-2008
--
-- Descripción:
--   Verifica el procesador completo ejecutando el programa
--   cargado en instructions.txt.
--
--   Programa de prueba (11 instrucciones, cubre TODAS las
--   familias obligatorias del subset RV32I):
--
--   Dir   Hex         Mnemónico              Familia  Resultado esperado
--   0x00  0x000030B7  LUI  x1,  3            U        x1  = 0x00003000
--   0x04  0x00A00113  ADDI x2,  x0, 10       I        x2  = 10
--   0x08  0x00700193  ADDI x3,  x0, 7        I        x3  = 7
--   0x0C  0x00310233  ADD  x4,  x2, x3       R        x4  = 17
--   0x10  0x403102B3  SUB  x5,  x2, x3       R        x5  = 3
--   0x14  0x00317333  AND  x6,  x2, x3       R        x6  = 2
--   0x18  0x00402023  SW   x4,  0(x0)        S        MEM[0] = 17
--   0x1C  0x00002383  LW   x7,  0(x0)        Load     x7  = 17
--   0x20  0x00721463  BNE  x4,  x7, +8       B        NO salta (x4==x7==17) -> PC=0x24
--   0x24  0x06300413  ADDI x8,  x0, 99       I        x8  = 99
--   0x28  0x00000FEF  JAL  x31, 0             J        x31 = 0x2C, bucle en 0x28
--
--   Resultados observables:
--     x1=0x00003000, x2=10, x3=7, x4=17, x5=3, x6=2, x7=17, x8=99
--     MEM[0] = 0x00000011 (17 en decimal)
--     BNE NO salta (x4==x7), por lo que x8 sí se carga con 99
--     JAL crea un bucle infinito en 0x28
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
        --   Ciclo  4     : LUI  x1, 3          x1  -> 0x00003000
        --   Ciclo  5     : ADDI x2, x0, 10     x2  -> 10
        --   Ciclo  6     : ADDI x3, x0, 7      x3  -> 7
        --   Ciclo  7     : ADD  x4, x2, x3     x4  -> 17
        --   Ciclo  8     : SUB  x5, x2, x3     x5  -> 3
        --   Ciclo  9     : AND  x6, x2, x3     x6  -> 2
        --   Ciclo 10     : SW   x4, 0(x0)      MEM[0] = 17
        --   Ciclo 11     : LW   x7, 0(x0)      x7  -> 17
        --   Ciclo 12     : BNE  x4, x7, +8     NO salta (x4==x7==17)
        --   Ciclo 13     : ADDI x8, x0, 99     x8  -> 99
        --   Ciclo 14+    : JAL  x31, 0         bucle en 0x28
        wait for T * 22; -- 25 ciclos totales

        -- ---- Verificaciones básicas ----
        assert dbg_pc /= x"00000000"
            report "AVISO: PC = 0 tras 25 ciclos, verifica reset" severity warning;

        assert dbg_pc = x"00000028"
            report "AVISO: PC final esperado 0x28 (JAL loop), obtenido 0x" & to_hstring(dbg_pc)
            severity warning;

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
