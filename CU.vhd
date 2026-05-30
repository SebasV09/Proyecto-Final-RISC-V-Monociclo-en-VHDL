-- =============================================================
-- Entidad : CU (Control Unit)
-- Proyecto : Procesador RISC-V RV32I Monociclo
-- Estándar : VHDL-2008
--
-- Descripción:
--   Decodifica los campos opcode (bits 6-0), funct3 (bits 14-12)
--   y funct7_5 (bit 30) de la instrucción de 32 bits y genera
--   todas las señales de control del datapath monociclo.
--
-- Señales de salida — semántica:
--   RUWr      : '1' → el banco de registros escribe en rd
--   ALUSrc    : '0' → 2do operando ALU = rs2
--               '1' → 2do operando ALU = inmediato extendido
--   ALUOp     : 4 bits que seleccionan la operación ALU
--               (ver constantes ALU_OP_* más abajo)
--   BrOp      : 3 bits que seleccionan la condición de branch
--               para la BU (Branch Unit)
--   BrEn      : '1' → la instrucción es un branch (B-type o JAL)
--   DmWr      : '1' → escribe en memoria de datos (Store)
--   DmCtrl    : 3 bits para controlar ancho y extensión de
--               lectura/escritura en DM (funct3 re-enrutado)
--   RUDataSrc : "00" → WB desde ALU result
--               "01" → WB desde DM (load)
--               "10" → WB = PC+4 (JAL)
--               "11" → WB = inmediato U extendido (LUI)
--   ImmSel    : 3 bits que seleccionan formato de inmediato en IU
--               "000"=I  "001"=S  "010"=B  "011"=U  "100"=J
--
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;

entity CU is
    port (
        instr     : in  std_logic_vector(31 downto 0); -- Instrucción completa

        -- ---- Señales hacia el datapath ----
        RUWr      : out std_logic;                      -- Escritura en banco de registros
        ALUSrc    : out std_logic;                      -- Fuente 2do operando ALU
        ALUOp     : out std_logic_vector(3 downto 0);  -- Operación ALU
        BrOp      : out std_logic_vector(2 downto 0);  -- Condición de branch (→ BU)
        BrEn      : out std_logic;                      -- Habilitación de branch/salto
        DmWr      : out std_logic;                      -- Escritura en memoria de datos
        DmCtrl    : out std_logic_vector(2 downto 0);  -- Control DM (ancho + signo)
        RUDataSrc : out std_logic_vector(1 downto 0);  -- Fuente de escritura en RU
        ImmSel    : out std_logic_vector(2 downto 0)   -- Selector de formato inmediato
    );
end entity CU;

architecture rtl of CU is

    -- ---- Campos de la instrucción ----
    alias opcode  : std_logic_vector(6  downto 0) is instr(6  downto 0);
    alias funct3  : std_logic_vector(2  downto 0) is instr(14 downto 12);
    alias funct7_5 : std_logic                    is instr(30);

    -- ================================================================
    -- Constantes de opcode RV32I
    -- ================================================================
    constant OP_R      : std_logic_vector(6 downto 0) := "0110011"; -- Tipo R
    constant OP_I_ALU  : std_logic_vector(6 downto 0) := "0010011"; -- Tipo I aritmético
    constant OP_LOAD   : std_logic_vector(6 downto 0) := "0000011"; -- Load
    constant OP_STORE  : std_logic_vector(6 downto 0) := "0100011"; -- Store
    constant OP_BRANCH : std_logic_vector(6 downto 0) := "1100011"; -- Branch
    constant OP_LUI    : std_logic_vector(6 downto 0) := "0110111"; -- LUI
    constant OP_JAL    : std_logic_vector(6 downto 0) := "1101111"; -- JAL

    -- ================================================================
    -- Codificación ALUOp (4 bits)
    --   Deben coincidir con la tabla de operaciones de ALU.vhd
    -- ================================================================
    constant ALU_ADD  : std_logic_vector(3 downto 0) := "0000";
    constant ALU_SUB  : std_logic_vector(3 downto 0) := "0001";
    constant ALU_AND  : std_logic_vector(3 downto 0) := "0010";
    constant ALU_OR   : std_logic_vector(3 downto 0) := "0011";
    constant ALU_XOR  : std_logic_vector(3 downto 0) := "0100";
    constant ALU_SLL  : std_logic_vector(3 downto 0) := "0101";
    constant ALU_SRL  : std_logic_vector(3 downto 0) := "0110";
    constant ALU_SRA  : std_logic_vector(3 downto 0) := "0111";
    constant ALU_SLT  : std_logic_vector(3 downto 0) := "1000";
    constant ALU_SLTU : std_logic_vector(3 downto 0) := "1001";
    constant ALU_PASS : std_logic_vector(3 downto 0) := "1010"; -- Pasa operando A (LUI/JAL)

    -- ================================================================
    -- Codificación ImmSel
    -- ================================================================
    constant IMM_I : std_logic_vector(2 downto 0) := "000";
    constant IMM_S : std_logic_vector(2 downto 0) := "001";
    constant IMM_B : std_logic_vector(2 downto 0) := "010";
    constant IMM_U : std_logic_vector(2 downto 0) := "011";
    constant IMM_J : std_logic_vector(2 downto 0) := "100";

    -- ================================================================
    -- Codificación BrOp (refleja funct3 de instrucción Branch)
    -- La BU interpreta estos valores para evaluar la condición.
    -- ================================================================
    constant BR_BEQ  : std_logic_vector(2 downto 0) := "000";
    constant BR_BNE  : std_logic_vector(2 downto 0) := "001";
    constant BR_BLT  : std_logic_vector(2 downto 0) := "100";
    constant BR_BGE  : std_logic_vector(2 downto 0) := "101";
    constant BR_BLTU : std_logic_vector(2 downto 0) := "110";
    constant BR_BGEU : std_logic_vector(2 downto 0) := "111";
    constant BR_JAL  : std_logic_vector(2 downto 0) := "010"; -- Salto incondicional

begin

    -- ================================================================
    -- Proceso de decodificación combinacional
    -- ================================================================
    decode : process(opcode, funct3, funct7_5)
    begin
        -- ---- Valores por defecto (instrucción NOP / desconocida) ----
        RUWr      <= '0';
        ALUSrc    <= '0';
        ALUOp     <= ALU_ADD;
        BrOp      <= BR_BEQ;
        BrEn      <= '0';
        DmWr      <= '0';
        DmCtrl    <= "000";
        RUDataSrc <= "00";
        ImmSel    <= IMM_I;

        case opcode is

            -- ============================================================
            -- Tipo R: ADD SUB AND OR XOR SLL SRL SRA SLT SLTU
            --   ALUSrc=0 (rs2), escritura en RU desde ALU
            -- ============================================================
            when OP_R =>
                RUWr      <= '1';
                ALUSrc    <= '0';
                RUDataSrc <= "00";  -- WB ← ALU result
                ImmSel    <= IMM_I; -- No importa (no hay inmediato)
                BrEn      <= '0';
                DmWr      <= '0';
                -- Selección de operación según funct3 / funct7_5
                case funct3 is
                    when "000" =>
                        if funct7_5 = '1' then
                            ALUOp <= ALU_SUB; -- SUB
                        else
                            ALUOp <= ALU_ADD; -- ADD
                        end if;
                    when "111" => ALUOp <= ALU_AND;
                    when "110" => ALUOp <= ALU_OR;
                    when "100" => ALUOp <= ALU_XOR;
                    when "001" => ALUOp <= ALU_SLL;
                    when "101" =>
                        if funct7_5 = '1' then
                            ALUOp <= ALU_SRA; -- SRA
                        else
                            ALUOp <= ALU_SRL; -- SRL
                        end if;
                    when "010" => ALUOp <= ALU_SLT;
                    when "011" => ALUOp <= ALU_SLTU;
                    when others => ALUOp <= ALU_ADD;
                end case;

            -- ============================================================
            -- Tipo I aritmético: ADDI ANDI ORI XORI SLLI SRLI SRAI SLTI SLTIU
            --   ALUSrc=1 (inmediato), escritura en RU desde ALU
            -- ============================================================
            when OP_I_ALU =>
                RUWr      <= '1';
                ALUSrc    <= '1';   -- operando B = inmediato
                RUDataSrc <= "00";
                ImmSel    <= IMM_I;
                BrEn      <= '0';
                DmWr      <= '0';
                case funct3 is
                    when "000" => ALUOp <= ALU_ADD;  -- ADDI
                    when "111" => ALUOp <= ALU_AND;  -- ANDI
                    when "110" => ALUOp <= ALU_OR;   -- ORI
                    when "100" => ALUOp <= ALU_XOR;  -- XORI
                    when "001" => ALUOp <= ALU_SLL;  -- SLLI
                    when "101" =>
                        if funct7_5 = '1' then
                            ALUOp <= ALU_SRA;        -- SRAI
                        else
                            ALUOp <= ALU_SRL;        -- SRLI
                        end if;
                    when "010" => ALUOp <= ALU_SLT;  -- SLTI
                    when "011" => ALUOp <= ALU_SLTU; -- SLTIU
                    when others => ALUOp <= ALU_ADD;
                end case;

            -- ============================================================
            -- Load: LB LH LW LBU LHU
            --   ALU calcula dirección = rs1 + imm_I
            --   WB ← dato leído de DM
            -- ============================================================
            when OP_LOAD =>
                RUWr      <= '1';
                ALUSrc    <= '1';
                ALUOp     <= ALU_ADD;  -- dirección = rs1 + imm
                RUDataSrc <= "01";     -- WB ← dato DM
                ImmSel    <= IMM_I;
                BrEn      <= '0';
                DmWr      <= '0';
                DmCtrl    <= funct3;   -- LB=000 LH=001 LW=010 LBU=100 LHU=101

            -- ============================================================
            -- Store: SB SH SW
            --   ALU calcula dirección = rs1 + imm_S
            --   No escribe en RU
            -- ============================================================
            when OP_STORE =>
                RUWr      <= '0';
                ALUSrc    <= '1';
                ALUOp     <= ALU_ADD;
                RUDataSrc <= "00";    -- No importa (RUWr='0')
                ImmSel    <= IMM_S;
                BrEn      <= '0';
                DmWr      <= '1';
                DmCtrl    <= funct3;  -- SB=000 SH=001 SW=010

            -- ============================================================
            -- Branch: BEQ BNE BLT BGE BLTU BGEU
            --   ALU compara rs1 y rs2 (SUB para BEQ/BNE/BLT/BGE,
            --   comparación sin signo la gestiona la BU directamente).
            --   BrEn='1' activa la BU; BrOp replica funct3.
            --   No escribe en RU ni DM.
            -- ============================================================
            when OP_BRANCH =>
                RUWr      <= '0';
                ALUSrc    <= '0';     -- compara rs1 vs rs2
                ALUOp     <= ALU_SUB; -- BU recibe rs1 y rs2 directamente
                RUDataSrc <= "00";
                ImmSel    <= IMM_B;
                BrEn      <= '1';
                DmWr      <= '0';
                BrOp      <= funct3;  -- BEQ=000 BNE=001 BLT=100 BGE=101 BLTU=110 BGEU=111

            -- ============================================================
            -- LUI: carga inmediato U en los 20 bits altos de rd
            --   La IU genera imm << 12; la ALU lo pasa sin cambios.
            --   WB ← inmediato U extendido
            -- ============================================================
            when OP_LUI =>
                RUWr      <= '1';
                ALUSrc    <= '1';
                ALUOp     <= ALU_PASS; -- Pasa el inmediato directamente
                RUDataSrc <= "11";     -- WB ← imm U
                ImmSel    <= IMM_U;
                BrEn      <= '0';
                DmWr      <= '0';

            -- ============================================================
            -- JAL: salto incondicional, guarda PC+4 en rd
            --   BrEn='1', BrOp=BR_JAL (siempre salta)
            --   WB ← PC+4
            -- ============================================================
            when OP_JAL =>
                RUWr      <= '1';
                ALUSrc    <= '1';
                ALUOp     <= ALU_ADD;  -- PC+imm_J calcula dirección destino
                RUDataSrc <= "10";     -- WB ← PC+4 (dirección de retorno)
                ImmSel    <= IMM_J;
                BrEn      <= '1';
                BrOp      <= BR_JAL;   -- Salto incondicional
                DmWr      <= '0';

            -- ============================================================
            -- Instrucción desconocida / NOP
            -- ============================================================
            when others =>
                null; -- Valores por defecto ya asignados al inicio

        end case;
    end process decode;

end architecture rtl;
