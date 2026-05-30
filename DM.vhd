-- =============================================================
-- Entidad : DM (Data Memory)
-- Proyecto : Procesador RISC-V RV32I Monociclo
-- Estándar : VHDL-2008
--
-- Descripción:
--   Memoria de datos byte-direccionable de 1 KB (1024 bytes).
--   - Escritura síncrona en flanco de subida cuando dm_wr='1'.
--   - Lectura asíncrona (combinacional).
--   - dm_ctrl refleja funct3 de la instrucción:
--
--   dm_ctrl  Load        Store
--   "000"    LB  (sign)  SB (byte)
--   "001"    LH  (sign)  SH (halfword)
--   "010"    LW          SW (word)
--   "100"    LBU (zero)  —
--   "101"    LHU (zero)  —
--
--   Para stores, solo se usa dm_ctrl[1:0] para determinar el
--   ancho de escritura.
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity DM is
    port (
        clk     : in  std_logic;
        addr    : in  std_logic_vector(31 downto 0);
        wr_data : in  std_logic_vector(31 downto 0);
        dm_wr   : in  std_logic;
        dm_ctrl : in  std_logic_vector(2  downto 0);
        rd_data : out std_logic_vector(31 downto 0)
    );
end entity DM;

architecture rtl of DM is

    constant MEM_SIZE : integer := 1024; -- bytes
    type mem_t is array (0 to MEM_SIZE - 1) of std_logic_vector(7 downto 0);
    signal mem : mem_t := (others => (others => '0'));

    -- Dirección base alineada al byte (ignoramos bit [1:0] para word/half,
    -- pero la DM siempre opera desde la dirección exacta indicada)
    alias byte_addr : std_logic_vector(9 downto 0) is addr(9 downto 0);

begin

    -- ============================================================
    -- Escritura síncrona
    -- ============================================================
    wr_proc : process(clk)
        variable ba : integer;
    begin
        if rising_edge(clk) then
            if dm_wr = '1' then
                ba := to_integer(unsigned(byte_addr));
                case dm_ctrl(1 downto 0) is
                    when "00" => -- SB: escribe 1 byte
                        mem(ba) <= wr_data(7 downto 0);
                    when "01" => -- SH: escribe 2 bytes (little-endian)
                        mem(ba)   <= wr_data(7  downto 0);
                        mem(ba+1) <= wr_data(15 downto 8);
                    when others => -- SW: escribe 4 bytes (little-endian)
                        mem(ba)   <= wr_data(7  downto 0);
                        mem(ba+1) <= wr_data(15 downto 8);
                        mem(ba+2) <= wr_data(23 downto 16);
                        mem(ba+3) <= wr_data(31 downto 24);
                end case;
            end if;
        end if;
    end process;

    -- ============================================================
    -- Lectura asíncrona con extensión de signo / cero
    -- ============================================================
    rd_proc : process(addr, dm_ctrl, mem)
        variable ba   : integer;
        variable b0   : std_logic_vector(7  downto 0);
        variable h0   : std_logic_vector(15 downto 0);
        variable w0   : std_logic_vector(31 downto 0);
    begin
        ba := to_integer(unsigned(byte_addr));
        b0 := mem(ba);
        h0 := mem(ba+1) & mem(ba);   -- little-endian halfword
        w0 := mem(ba+3) & mem(ba+2) & mem(ba+1) & mem(ba); -- little-endian word

        case dm_ctrl is
            when "000" => -- LB: signo desde byte
                rd_data <= (31 downto 8 => b0(7)) & b0;
            when "001" => -- LH: signo desde halfword
                rd_data <= (31 downto 16 => h0(15)) & h0;
            when "010" => -- LW: palabra completa
                rd_data <= w0;
            when "100" => -- LBU: cero-extendido byte
                rd_data <= (31 downto 8 => '0') & b0;
            when "101" => -- LHU: cero-extendido halfword
                rd_data <= (31 downto 16 => '0') & h0;
            when others =>
                rd_data <= (others => '0');
        end case;
    end process;

end architecture rtl;
