-- =============================================================
-- Entidad : IU (Immediate Unit / Extensor de Inmediatos)
-- Proyecto : Procesador RISC-V RV32I Monociclo
-- Estándar : VHDL-2008
--
-- Descripción:
--   Extrae y extiende en signo el inmediato de la instrucción
--   según el formato RV32I seleccionado por imm_sel.
--
--   imm_sel  Formato  Instrucciones
--   "000"      I      ADDI, LW, JALR, ...
--   "001"      S      SW, SH, SB
--   "010"      B      BEQ, BNE, BLT, ...
--   "011"      U      LUI, AUIPC
--   "100"      J      JAL
--
-- Codificación de inmediatos RV32I (referencia):
--   I: instr[31:20]
--   S: {instr[31:25], instr[11:7]}
--   B: {instr[31], instr[7], instr[30:25], instr[11:8], 0}
--   U: {instr[31:12], 12'b0}
--   J: {instr[31], instr[19:12], instr[20], instr[30:21], 0}
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;

entity IU is
    port (
        instr   : in  std_logic_vector(31 downto 0);
        imm_sel : in  std_logic_vector(2  downto 0);
        imm_out : out std_logic_vector(31 downto 0)
    );
end entity IU;

architecture rtl of IU is
    -- Bit de signo (siempre instr[31])
    alias sign : std_logic is instr(31);
begin

    process(instr, imm_sel)
    begin
        case imm_sel is

            -- ---- Formato I ----
            -- imm[11:0] = instr[31:20], extendido en signo
            when "000" =>
                imm_out <= (31 downto 12 => sign) & instr(31 downto 20);

            -- ---- Formato S ----
            -- imm[11:5] = instr[31:25], imm[4:0] = instr[11:7]
            when "001" =>
                imm_out <= (31 downto 12 => sign)
                           & instr(31 downto 25)
                           & instr(11 downto 7);

            -- ---- Formato B ----
            -- imm[12]  = instr[31]
            -- imm[11]  = instr[7]
            -- imm[10:5]= instr[30:25]
            -- imm[4:1] = instr[11:8]
            -- imm[0]   = '0'  (siempre múltiplo de 2)
            when "010" =>
                imm_out <= (31 downto 13 => sign)
                           & sign             -- imm[12]
                           & instr(7)         -- imm[11]
                           & instr(30 downto 25) -- imm[10:5]
                           & instr(11 downto 8)  -- imm[4:1]
                           & '0';             -- imm[0]

            -- ---- Formato U ----
            -- imm[31:12] = instr[31:12], imm[11:0] = 0
            when "011" =>
                imm_out <= instr(31 downto 12) & (11 downto 0 => '0');

            -- ---- Formato J ----
            -- imm[20]   = instr[31]
            -- imm[19:12]= instr[19:12]
            -- imm[11]   = instr[20]
            -- imm[10:1] = instr[30:21]
            -- imm[0]    = '0'
            when "100" =>
                imm_out <= (31 downto 21 => sign)
                           & sign                  -- imm[20]
                           & instr(19 downto 12)   -- imm[19:12]
                           & instr(20)             -- imm[11]
                           & instr(30 downto 21)   -- imm[10:1]
                           & '0';                  -- imm[0]

            when others =>
                imm_out <= (others => '0');

        end case;
    end process;

end architecture rtl;
