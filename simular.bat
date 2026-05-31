@echo off
REM =============================================================
REM simular.bat — Compila, elabora y simula el monociclo RISC-V
REM Ejecutar desde la carpeta monociclo_vhdl\
REM Requiere: GHDL (mcode UCRT64) en el PATH
REM =============================================================

echo [1/3] Analizando fuentes...
ghdl -a --std=08 ^
  tb_helpers_pkg.vhd ^
  PC.vhd ^
  MuxPC.vhd ^
  IM.vhd ^
  CU.vhd ^
  RU.vhd ^
  IU.vhd ^
  ALU.vhd ^
  BU.vhd ^
  DM.vhd ^
  monociclo.vhd ^
  PC_tb.vhd ^
  MuxPC_tb.vhd ^
  IM_tb.vhd ^
  RU_tb.vhd ^
  IU_tb.vhd ^
  ALU_tb.vhd ^
  BU_tb.vhd ^
  DM_tb.vhd ^
  CU_tb.vhd ^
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
"C:\Users\Usuario\Documents\Aplicaciones\gtkwave\gtkwave64\bin\gtkwave.exe" monociclo_tb.vcd
goto :eof

:error
echo ERROR en el paso anterior. Revision requerida.
exit /b 1
