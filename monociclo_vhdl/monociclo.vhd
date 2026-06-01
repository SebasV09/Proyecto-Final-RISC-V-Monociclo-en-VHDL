-- =============================================================
-- Entidad : monociclo
-- Proyecto : Procesador RISC-V RV32I Monociclo
-- Estándar : VHDL-2008
--
-- Descripción:
--   Top-level que instancia y cablea los 9 módulos del datapath
--   más la unidad de control, implementando el ciclo completo:
--     Fetch → Decode → Execute → Memory → Write-Back
--
-- Puertos de depuración (dbg_*) exponen señales internas hacia
--   el testbench; en Quartus pueden asignarse a LEDs/GPIO.
--
-- Estructura de señales internas:
--   - s_pc_out       : dirección actual del PC
--   - s_pc_plus4     : PC + 4 (calculado combinacionalmente)
--   - s_next_pc      : salida del MuxPC → entrada del PC
--   - s_instr        : instrucción leída desde IM
--   - s_rs1, s_rs2   : datos leídos del banco de registros
--   - s_imm          : inmediato extendido desde IU
--   - s_alu_b        : 2do operando ALU (rs2 o inmediato)
--   - s_alu_result   : resultado de la ALU
--   - s_branch_taken : '1' si la condición de branch se cumple
--   - s_branch_target: dirección destino de salto (PC+imm)
--   - s_dm_read      : dato leído de la memoria de datos
--   - s_wb_data      : dato a escribir en el banco de registros
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity monociclo is
    port (
        clk       : in  std_logic;
        reset     : in  std_logic;
        -- Puertos de depuración (opcionales; útiles en FPGA)
        dbg_pc    : out std_logic_vector(31 downto 0);
        dbg_instr : out std_logic_vector(31 downto 0)
    );
end entity monociclo;

architecture structural of monociclo is

    -- ================================================================
    -- Declaraciones de componentes
    -- ================================================================

    component PC is
        port (
            clk     : in  std_logic;
            reset   : in  std_logic;
            next_pc : in  std_logic_vector(31 downto 0);
            pc_out  : out std_logic_vector(31 downto 0)
        );
    end component;

    component MuxPC is
        port (
            pc_plus4     : in  std_logic_vector(31 downto 0);
            branch_target: in  std_logic_vector(31 downto 0);
            branch_taken : in  std_logic;
            next_pc      : out std_logic_vector(31 downto 0)
        );
    end component;

    component IM is
        port (
            addr  : in  std_logic_vector(31 downto 0);
            instr : out std_logic_vector(31 downto 0)
        );
    end component;

    component RU is
        port (
            clk    : in  std_logic;
            rs1    : in  std_logic_vector(4  downto 0);
            rs2    : in  std_logic_vector(4  downto 0);
            rd     : in  std_logic_vector(4  downto 0);
            wr_en  : in  std_logic;
            wr_data: in  std_logic_vector(31 downto 0);
            r1_data: out std_logic_vector(31 downto 0);
            r2_data: out std_logic_vector(31 downto 0)
        );
    end component;

    component IU is
        port (
            instr  : in  std_logic_vector(31 downto 0);
            imm_sel: in  std_logic_vector(2  downto 0);
            imm_out: out std_logic_vector(31 downto 0)
        );
    end component;

    component ALU is
        port (
            op_a   : in  std_logic_vector(31 downto 0);
            op_b   : in  std_logic_vector(31 downto 0);
            alu_op : in  std_logic_vector(3  downto 0);
            result : out std_logic_vector(31 downto 0)
        );
    end component;

    component BU is
        port (
            rs1         : in  std_logic_vector(31 downto 0);
            rs2         : in  std_logic_vector(31 downto 0);
            br_op       : in  std_logic_vector(2  downto 0);
            br_en       : in  std_logic;
            branch_taken: out std_logic
        );
    end component;

    component DM is
        port (
            clk      : in  std_logic;
            addr     : in  std_logic_vector(31 downto 0);
            wr_data  : in  std_logic_vector(31 downto 0);
            dm_wr    : in  std_logic;
            dm_ctrl  : in  std_logic_vector(2  downto 0);
            rd_data  : out std_logic_vector(31 downto 0)
        );
    end component;

    component CU is
        port (
            instr     : in  std_logic_vector(31 downto 0);
            RUWr      : out std_logic;
            ALUSrc    : out std_logic;
            ALUOp     : out std_logic_vector(3 downto 0);
            BrOp      : out std_logic_vector(2 downto 0);
            BrEn      : out std_logic;
            DmWr      : out std_logic;
            DmCtrl    : out std_logic_vector(2 downto 0);
            RUDataSrc : out std_logic_vector(1 downto 0);
            ImmSel    : out std_logic_vector(2 downto 0)
        );
    end component;

    -- ================================================================
    -- Señales internas del datapath
    -- ================================================================

    -- ---- Fetch ----
    signal s_pc_out        : std_logic_vector(31 downto 0);
    signal s_pc_plus4      : std_logic_vector(31 downto 0);
    signal s_next_pc       : std_logic_vector(31 downto 0);
    signal s_instr         : std_logic_vector(31 downto 0);

    -- ---- Decode ----
    signal s_rs1_data      : std_logic_vector(31 downto 0);
    signal s_rs2_data      : std_logic_vector(31 downto 0);
    signal s_imm           : std_logic_vector(31 downto 0);

    -- ---- Control ----
    signal s_ru_wr         : std_logic;
    signal s_alu_src       : std_logic;
    signal s_alu_op        : std_logic_vector(3 downto 0);
    signal s_br_op         : std_logic_vector(2 downto 0);
    signal s_br_en         : std_logic;
    signal s_dm_wr         : std_logic;
    signal s_dm_ctrl       : std_logic_vector(2 downto 0);
    signal s_ru_data_src   : std_logic_vector(1 downto 0);
    signal s_imm_sel       : std_logic_vector(2 downto 0);

    -- ---- Execute ----
    signal s_alu_b         : std_logic_vector(31 downto 0); -- Mux ALUSrc
    signal s_alu_result    : std_logic_vector(31 downto 0);
    signal s_branch_taken  : std_logic;
    signal s_branch_target : std_logic_vector(31 downto 0);

    -- ---- Memory / Write-Back ----
    signal s_dm_rd_data    : std_logic_vector(31 downto 0);
    signal s_wb_data       : std_logic_vector(31 downto 0); -- Mux Write-Back

begin

    -- ================================================================
    -- PC+4 (combinacional)
    -- ================================================================
    s_pc_plus4 <= std_logic_vector(unsigned(s_pc_out) + 4);

    -- ================================================================
    -- Dirección destino de branch/JAL: PC + inmediato extendido
    -- ================================================================
    s_branch_target <= std_logic_vector(unsigned(s_pc_out) + unsigned(s_imm));

    -- ================================================================
    -- Mux ALUSrc: selecciona operando B de la ALU
    --   '0' → rs2_data   '1' → inmediato extendido
    -- ================================================================
    s_alu_b <= s_imm when s_alu_src = '1' else s_rs2_data;

    -- ================================================================
    -- Mux Write-Back (Mux RUDataSrc)
    --   "00" → ALU result
    --   "01" → dato leído DM
    --   "10" → PC+4 (JAL)
    --   "11" → inmediato U (LUI)
    -- ================================================================
    with s_ru_data_src select
        s_wb_data <= s_alu_result  when "00",
                     s_dm_rd_data  when "01",
                     s_pc_plus4    when "10",
                     s_imm         when "11",
                     s_alu_result  when others;

    -- ================================================================
    -- Instancias de los módulos
    -- ================================================================

    inst_pc : PC
        port map (
            clk     => clk,
            reset   => reset,
            next_pc => s_next_pc,
            pc_out  => s_pc_out
        );

    inst_muxpc : MuxPC
        port map (
            pc_plus4      => s_pc_plus4,
            branch_target => s_branch_target,
            branch_taken  => s_branch_taken,
            next_pc       => s_next_pc
        );

    inst_im : IM
        port map (
            addr  => s_pc_out,
            instr => s_instr
        );

    inst_cu : CU
        port map (
            instr     => s_instr,
            RUWr      => s_ru_wr,
            ALUSrc    => s_alu_src,
            ALUOp     => s_alu_op,
            BrOp      => s_br_op,
            BrEn      => s_br_en,
            DmWr      => s_dm_wr,
            DmCtrl    => s_dm_ctrl,
            RUDataSrc => s_ru_data_src,
            ImmSel    => s_imm_sel
        );

    inst_ru : RU
        port map (
            clk     => clk,
            rs1     => s_instr(19 downto 15),
            rs2     => s_instr(24 downto 20),
            rd      => s_instr(11 downto  7),
            wr_en   => s_ru_wr,
            wr_data => s_wb_data,
            r1_data => s_rs1_data,
            r2_data => s_rs2_data
        );

    inst_iu : IU
        port map (
            instr   => s_instr,
            imm_sel => s_imm_sel,
            imm_out => s_imm
        );

    inst_alu : ALU
        port map (
            op_a    => s_rs1_data,
            op_b    => s_alu_b,
            alu_op  => s_alu_op,
            result  => s_alu_result
        );

    inst_bu : BU
        port map (
            rs1          => s_rs1_data,
            rs2          => s_rs2_data,
            br_op        => s_br_op,
            br_en        => s_br_en,
            branch_taken => s_branch_taken
        );

    inst_dm : DM
        port map (
            clk     => clk,
            addr    => s_alu_result,
            wr_data => s_rs2_data,
            dm_wr   => s_dm_wr,
            dm_ctrl => s_dm_ctrl,
            rd_data => s_dm_rd_data
        );

    -- ================================================================
    -- Salidas de depuración
    -- ================================================================
    dbg_pc    <= s_pc_out;
    dbg_instr <= s_instr;

end architecture structural;
