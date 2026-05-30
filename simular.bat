@echo off
REM =============================================================
REM simular.bat — Compila, elabora y simula el monociclo RISC-V
REM Ejecutar desde la carpeta monociclo_vhdl\
REM Requiere: GHDL (mcode UCRT64) en el PATH
REM =============================================================

echo [1/3] Analizando fuentes...
ghdl -a --std=08 ^
  tb_helpers_pkg.vhd ^
  PC/PC.vhd ^
  MuxPC/MuxPC.vhd ^
  IM/IM.vhd ^
  CU/CU.vhd ^
  RU/RU.vhd ^
  IU/IU.vhd ^
  ALU/ALU.vhd ^
  BU/BU.vhd ^
  DM/DM.vhd ^
  monociclo.vhd ^
  monociclo_tb.vhd
if %errorlevel% neq 0 goto :error

echo [2/3] Elaborando testbench...
ghdl -e --std=08 monociclo_tb
if %errorlevel% neq 0 goto :error

echo [3/3] Ejecutando simulacion (800 ns)...
ghdl -r --std=08 monociclo_tb --vcd=monociclo_tb.vcd --stop-time=800ns
if %errorlevel% neq 0 goto :error

echo.
echo Simulacion completada. Abriendo GTKWave...
gtkwave monociclo_tb.vcd
goto :eof

:error
echo ERROR en el paso anterior. Revision requerida.
exit /b 1
