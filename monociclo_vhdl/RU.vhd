-- =============================================================
-- Entidad : RU (Register Unit / Banco de Registros)
-- Proyecto : Procesador RISC-V RV32I Monociclo
-- Estándar : VHDL-2008
--
-- Descripción:
--   Banco de 32 registros de 32 bits.
--   - x0 (registro 0) siempre devuelve 0 y no puede escribirse.
--   - Lectura asíncrona (combinacional) en r1_data y r2_data.
--   - Escritura síncrona en flanco de subida cuando wr_en='1'.
--   - Si rd = rs1 o rd = rs2 y se escribe en el mismo ciclo,
--     la lectura devuelve el valor ANTERIOR (read-before-write).
--     Esto es correcto en el monociclo ya que la escritura
--     ocurre al final del ciclo y la lectura al principio.
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity RU is
    port (
        clk     : in  std_logic;
        rs1     : in  std_logic_vector(4  downto 0); -- Dirección lectura 1
        rs2     : in  std_logic_vector(4  downto 0); -- Dirección lectura 2
        rd      : in  std_logic_vector(4  downto 0); -- Dirección escritura
        wr_en   : in  std_logic;                      -- Habilitación escritura
        wr_data : in  std_logic_vector(31 downto 0); -- Dato a escribir
        r1_data : out std_logic_vector(31 downto 0); -- Dato leído rs1
        r2_data : out std_logic_vector(31 downto 0)  -- Dato leído rs2
    );
end entity RU;

architecture rtl of RU is
    type regfile_t is array (0 to 31) of std_logic_vector(31 downto 0);
    signal regs : regfile_t := (others => (others => '0'));
begin

    -- Escritura síncrona (x0 nunca se escribe)
    wr_proc : process(clk)
    begin
        if rising_edge(clk) then
            if wr_en = '1' and rd /= "00000" then
                regs(to_integer(unsigned(rd))) <= wr_data;
            end if;
        end if;
    end process;

    -- Lectura asíncrona; x0 siempre devuelve 0
    r1_data <= (others => '0') when rs1 = "00000" else
               regs(to_integer(unsigned(rs1)));
    r2_data <= (others => '0') when rs2 = "00000" else
               regs(to_integer(unsigned(rs2)));

end architecture rtl;
