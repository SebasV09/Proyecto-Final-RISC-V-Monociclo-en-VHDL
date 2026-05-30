-- =============================================================
-- Entidad : MuxPC
-- Proyecto : Procesador RISC-V RV32I Monociclo
-- Estándar : VHDL-2008
-- Descripción:
--   Multiplexor 2:1 de 32 bits que selecciona el siguiente PC.
--   branch_taken='0' → next_pc = pc_plus4
--   branch_taken='1' → next_pc = branch_target (branch/JAL)
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;

entity MuxPC is
    port (
        pc_plus4      : in  std_logic_vector(31 downto 0);
        branch_target : in  std_logic_vector(31 downto 0);
        branch_taken  : in  std_logic;
        next_pc       : out std_logic_vector(31 downto 0)
    );
end entity MuxPC;

architecture rtl of MuxPC is
begin
    next_pc <= branch_target when branch_taken = '1' else pc_plus4;
end architecture rtl;
