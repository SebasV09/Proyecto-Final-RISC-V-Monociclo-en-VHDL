@echo off
REM =============================================================
REM test_modulos.bat — Compila y ejecuta los testbenches individuales
REM =============================================================

echo [1/2] Analizando fuentes (usando simular.bat seria ideal, pero aqui nos aseguramos)...
ghdl -a --std=08 ^
  tb_helpers_pkg.vhd ^
  PC.vhd MuxPC.vhd IM.vhd CU.vhd RU.vhd IU.vhd ALU.vhd BU.vhd DM.vhd ^
  PC_tb.vhd MuxPC_tb.vhd IM_tb.vhd RU_tb.vhd IU_tb.vhd ALU_tb.vhd BU_tb.vhd DM_tb.vhd CU_tb.vhd
if %errorlevel% neq 0 goto :error

echo [2/2] Ejecutando testbenches individuales...

echo --- PC ---
ghdl -e --std=08 PC_tb
ghdl -r --std=08 PC_tb --stop-time=200ns
if %errorlevel% neq 0 goto :error

echo --- MuxPC ---
ghdl -e --std=08 MuxPC_tb
ghdl -r --std=08 MuxPC_tb --stop-time=200ns
if %errorlevel% neq 0 goto :error

echo --- IM ---
ghdl -e --std=08 IM_tb
ghdl -r --std=08 IM_tb --stop-time=200ns
if %errorlevel% neq 0 goto :error

echo --- RU ---
ghdl -e --std=08 RU_tb
ghdl -r --std=08 RU_tb --stop-time=200ns
if %errorlevel% neq 0 goto :error

echo --- IU ---
ghdl -e --std=08 IU_tb
ghdl -r --std=08 IU_tb --stop-time=200ns
if %errorlevel% neq 0 goto :error

echo --- ALU ---
ghdl -e --std=08 ALU_tb
ghdl -r --std=08 ALU_tb --stop-time=200ns
if %errorlevel% neq 0 goto :error

echo --- BU ---
ghdl -e --std=08 BU_tb
ghdl -r --std=08 BU_tb --stop-time=200ns
if %errorlevel% neq 0 goto :error

echo --- DM ---
ghdl -e --std=08 DM_tb
ghdl -r --std=08 DM_tb --stop-time=200ns
if %errorlevel% neq 0 goto :error

echo --- CU ---
ghdl -e --std=08 CU_tb
ghdl -r --std=08 CU_tb --stop-time=200ns
if %errorlevel% neq 0 goto :error

echo.
echo =========================================================
echo Todos los modulos individuales pasaron sus pruebas con exito!
echo =========================================================
goto :eof

:error
echo ERROR: Un testbench fallo o hubo un error de compilacion.
exit /b 1
