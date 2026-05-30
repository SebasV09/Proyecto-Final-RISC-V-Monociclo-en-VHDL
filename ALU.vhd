-- =============================================================
-- Entidad : ALU (Arithmetic Logic Unit)
-- Proyecto : Procesador RISC-V RV32I Monociclo
-- Estándar : VHDL-2008
--
-- Descripción:
--   Realiza las operaciones aritmético-lógicas y de
--   desplazamiento requeridas por RV32I.
--   La tabla de alu_op coincide con las constantes definidas
--   en CU.vhd.
--
--   alu_op  Operación
--   0000    ADD   (op_a + op_b)
--   0001    SUB   (op_a - op_b)
--   0010    AND   (op_a & op_b)
--   0011    OR    (op_a | op_b)
--   0100    XOR   (op_a ^ op_b)
--   0101    SLL   (op_a << op_b[4:0])
--   0110    SRL   (op_a >> op_b[4:0], lógico)
--   0111    SRA   (op_a >> op_b[4:0], aritmético)
--   1000    SLT   (op_a < op_b, con signo  → 0 o 1)
--   1001    SLTU  (op_a < op_b, sin signo → 0 o 1)
--   1010    PASS  (op_b, para LUI)
--   otros   0x00000000
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ALU is
    port (
        op_a   : in  std_logic_vector(31 downto 0);
        op_b   : in  std_logic_vector(31 downto 0);
        alu_op : in  std_logic_vector(3  downto 0);
        result : out std_logic_vector(31 downto 0)
    );
end entity ALU;

architecture rtl of ALU is
    -- Cantidad de desplazamiento: solo los 5 bits bajos de op_b
    alias shamt : std_logic_vector(4 downto 0) is op_b(4 downto 0);
begin

    process(op_a, op_b, alu_op, shamt)
        variable a_s : signed(31 downto 0);
        variable b_s : signed(31 downto 0);
        variable a_u : unsigned(31 downto 0);
        variable b_u : unsigned(31 downto 0);
    begin
        a_s := signed(op_a);
        b_s := signed(op_b);
        a_u := unsigned(op_a);
        b_u := unsigned(op_b);

        case alu_op is
            when "0000" => -- ADD
                result <= std_logic_vector(a_s + b_s);
            when "0001" => -- SUB
                result <= std_logic_vector(a_s - b_s);
            when "0010" => -- AND
                result <= op_a and op_b;
            when "0011" => -- OR
                result <= op_a or op_b;
            when "0100" => -- XOR
                result <= op_a xor op_b;
            when "0101" => -- SLL
                result <= std_logic_vector(shift_left(a_u, to_integer(unsigned(shamt))));
            when "0110" => -- SRL (lógico)
                result <= std_logic_vector(shift_right(a_u, to_integer(unsigned(shamt))));
            when "0111" => -- SRA (aritmético)
                result <= std_logic_vector(shift_right(a_s, to_integer(unsigned(shamt))));
            when "1000" => -- SLT
                result <= (31 downto 1 => '0') &
                          ('1' when a_s < b_s else '0');
            when "1001" => -- SLTU
                result <= (31 downto 1 => '0') &
                          ('1' when a_u < b_u else '0');
            when "1010" => -- PASS (para LUI: pasa inmediato U)
                result <= op_b;
            when others =>
                result <= (others => '0');
        end case;
    end process;

end architecture rtl;
