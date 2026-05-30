-- =============================================================
-- Paquete : tb_helpers_pkg
-- Proyecto : Procesador RISC-V RV32I Monociclo
-- Estándar : VHDL-2008
-- Descripción:
--   Procedimientos auxiliares compartidos por todos los
--   testbenches del proyecto.
-- =============================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package tb_helpers_pkg is

    -- Imprime en hexadecimal un vector de 32 bits
    procedure print_hex(
        signal   val  : in std_logic_vector(31 downto 0);
        constant name : in string);

    -- Verifica igualdad y reporta error con nombre del test
    procedure assert_eq(
        signal   got  : in std_logic_vector(31 downto 0);
        constant exp  : in std_logic_vector(31 downto 0);
        constant name : in string);

end package tb_helpers_pkg;

package body tb_helpers_pkg is

    procedure print_hex(
        signal   val  : in std_logic_vector(31 downto 0);
        constant name : in string) is
    begin
        report name & " = 0x" & to_hstring(val) severity note;
    end procedure;

    procedure assert_eq(
        signal   got  : in std_logic_vector(31 downto 0);
        constant exp  : in std_logic_vector(31 downto 0);
        constant name : in string) is
    begin
        assert got = exp
            report "FALLO [" & name & "]: esperado 0x" & to_hstring(exp) &
                   " obtenido 0x" & to_hstring(got)
            severity error;
    end procedure;

end package body tb_helpers_pkg;
