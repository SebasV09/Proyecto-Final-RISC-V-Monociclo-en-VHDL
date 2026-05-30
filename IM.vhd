-- =============================================================
-- Entidad : IM (Instruction Memory)
-- Proyecto : Procesador RISC-V RV32I Monociclo
-- Estándar : VHDL-2008
--
-- Descripción:
--   ROM de instrucciones de 256 palabras de 32 bits.
--   Carga el contenido desde IM/instructions.txt al inicio
--   de la simulación usando textio.
--
--   Formato de instructions.txt:
--     Un byte por línea en binario (8 dígitos), cuatro líneas
--     por instrucción, primer byte = bits[31:24] (MSB).
--
--   La lectura es asíncrona (combinacional): la instrucción
--   aparece en el mismo ciclo en que se aplica la dirección.
--   Los 2 bits bajos de addr se ignoran (alineación a 4 bytes).
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity IM is
    port (
        addr  : in  std_logic_vector(31 downto 0);
        instr : out std_logic_vector(31 downto 0)
    );
end entity IM;

architecture rtl of IM is

    constant MEM_DEPTH : integer := 256; -- palabras de 32 bits
    type mem_t is array (0 to MEM_DEPTH - 1) of std_logic_vector(31 downto 0);

    -- -------------------------------------------------------
    -- Función de inicialización: lee instructions.txt
    -- Cada grupo de 4 líneas forma una palabra de 32 bits.
    -- -------------------------------------------------------
    impure function load_mem return mem_t is
        file     f    : text open read_mode is "IM/instructions.txt";
        variable l    : line;
        variable mem  : mem_t := (others => (others => '0'));
        variable byte : std_logic_vector(7 downto 0);
        variable word : std_logic_vector(31 downto 0);
        variable idx  : integer := 0;
    begin
        while not endfile(f) and idx < MEM_DEPTH loop
            word := (others => '0');
            for b in 3 downto 0 loop          -- 4 bytes, MSB primero
                if not endfile(f) then
                    readline(f, l);
                    read(l, byte);
                    word(b*8+7 downto b*8) := byte;
                end if;
            end loop;
            mem(idx) := word;
            idx := idx + 1;
        end loop;
        return mem;
    end function;

    signal rom : mem_t := load_mem;

begin
    -- Lectura asíncrona; addr[1:0] ignorados (instrucciones alineadas)
    instr <= rom(to_integer(unsigned(addr(9 downto 2))))
             when to_integer(unsigned(addr(9 downto 2))) < MEM_DEPTH
             else (others => '0');
end architecture rtl;
