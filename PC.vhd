-- =============================================================
-- Entidad : PC (Program Counter)
-- Proyecto : Procesador RISC-V RV32I Monociclo
-- Estándar : VHDL-2008
-- Descripción:
--   Registro de 32 bits que almacena la dirección de la
--   instrucción en ejecución.
--   - En cada flanco de subida del reloj, si reset = '1',
--     el PC se pone en 0x00000000.
--   - De lo contrario, captura el valor presente en next_pc.
--   - La salida pc_out es combinacional (refleja el registro).
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity PC is
    port (
        clk      : in  std_logic;                     -- Reloj del sistema
        reset    : in  std_logic;                     -- Reset síncrono activo alto
        next_pc  : in  std_logic_vector(31 downto 0); -- Siguiente dirección (desde MuxPC)
        pc_out   : out std_logic_vector(31 downto 0)  -- Dirección actual
    );
end entity PC;

architecture rtl of PC is
    -- Registro interno del PC
    signal pc_reg : std_logic_vector(31 downto 0) := (others => '0');
begin

    -- ----------------------------------------------------
    -- Proceso síncrono: actualización del PC
    -- ----------------------------------------------------
    pc_proc : process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                pc_reg <= (others => '0');   -- Reset síncrono → PC = 0
            else
                pc_reg <= next_pc;           -- Captura el siguiente PC
            end if;
        end if;
    end process pc_proc;

    -- Salida continua del registro
    pc_out <= pc_reg;

end architecture rtl;
