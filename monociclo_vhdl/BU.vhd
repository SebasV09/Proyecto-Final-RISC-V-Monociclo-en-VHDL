-- =============================================================
-- Entidad : BU (Branch Unit)
-- Proyecto : Procesador RISC-V RV32I Monociclo
-- Estándar : VHDL-2008
--
-- Descripción:
--   Evalúa la condición de salto y genera branch_taken.
--   Recibe los valores de rs1 y rs2 directamente del banco
--   de registros (no necesita el resultado de la ALU).
--
--   br_en='0'  → branch_taken siempre '0' (no es branch/JAL)
--   br_en='1'  → evalúa según br_op:
--
--   br_op  Instrucción  Condición
--   "000"  BEQ          rs1 == rs2
--   "001"  BNE          rs1 != rs2
--   "100"  BLT          rs1 <  rs2  (con signo)
--   "101"  BGE          rs1 >= rs2  (con signo)
--   "110"  BLTU         rs1 <  rs2  (sin signo)
--   "111"  BGEU         rs1 >= rs2  (sin signo)
--   "010"  JAL          siempre '1' (salto incondicional)
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity BU is
    port (
        rs1          : in  std_logic_vector(31 downto 0);
        rs2          : in  std_logic_vector(31 downto 0);
        br_op        : in  std_logic_vector(2  downto 0);
        br_en        : in  std_logic;
        branch_taken : out std_logic
    );
end entity BU;

architecture rtl of BU is
begin

    process(rs1, rs2, br_op, br_en)
        variable cond : std_logic;
    begin
        if br_en = '0' then
            branch_taken <= '0';
        else
            case br_op is
                when "000" => -- BEQ
                    cond := '1' when rs1 = rs2 else '0';
                when "001" => -- BNE
                    cond := '1' when rs1 /= rs2 else '0';
                when "100" => -- BLT  (con signo)
                    cond := '1' when signed(rs1) < signed(rs2) else '0';
                when "101" => -- BGE  (con signo)
                    cond := '1' when signed(rs1) >= signed(rs2) else '0';
                when "110" => -- BLTU (sin signo)
                    cond := '1' when unsigned(rs1) < unsigned(rs2) else '0';
                when "111" => -- BGEU (sin signo)
                    cond := '1' when unsigned(rs1) >= unsigned(rs2) else '0';
                when "010" => -- JAL  (incondicional)
                    cond := '1';
                when others =>
                    cond := '0';
            end case;
            branch_taken <= cond;
        end if;
    end process;

end architecture rtl;
