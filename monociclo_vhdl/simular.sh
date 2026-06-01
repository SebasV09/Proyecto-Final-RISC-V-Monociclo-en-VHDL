#!/usr/bin/env bash
# =============================================================
# simular.sh — Compila, elabora y simula el monociclo RISC-V
# Ejecutar desde la carpeta monociclo_vhdl/
# Requiere: ghdl y gtkwave instalados
# =============================================================
set -e

echo "[1/3] Analizando fuentes..."
ghdl -a --std=08 \
  tb_helpers_pkg.vhd \
  PC/PC.vhd \
  MuxPC/MuxPC.vhd \
  IM/IM.vhd \
  CU/CU.vhd \
  RU/RU.vhd \
  IU/IU.vhd \
  ALU/ALU.vhd \
  BU/BU.vhd \
  DM/DM.vhd \
  monociclo.vhd \
  monociclo_tb.vhd

echo "[2/3] Elaborando testbench..."
ghdl -e --std=08 monociclo_tb

echo "[3/3] Ejecutando simulacion (800 ns)..."
ghdl -r --std=08 monociclo_tb --vcd=../monociclo_tb.vcd --stop-time=800ns

echo ""
echo "Simulacion completada. Abriendo GTKWave..."
gtkwave ../monociclo_tb.vcd &
