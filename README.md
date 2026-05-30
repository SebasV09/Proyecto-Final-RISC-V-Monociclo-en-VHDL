# Procesador RISC-V RV32I Monociclo — VHDL-2008

Universidad Tecnológica de Pereira · Arquitectura de Computadores · 2026-I

## Estructura del repositorio

```
monociclo_vhdl/
├── PC/          PC.vhd  PC_tb.vhd
├── MuxPC/       MuxPC.vhd  MuxPC_tb.vhd
├── IM/          IM.vhd  IM_tb.vhd  instructions.txt
├── RU/          RU.vhd  RU_tb.vhd
├── IU/          IU.vhd  IU_tb.vhd
├── ALU/         ALU.vhd  ALU_tb.vhd
├── BU/          BU.vhd  BU_tb.vhd
├── DM/          DM.vhd  DM_tb.vhd
├── CU/          CU.vhd  CU_tb.vhd
├── monociclo.vhd
├── monociclo_tb.vhd
├── tb_helpers_pkg.vhd
├── simular.bat   (Windows)
├── simular.sh    (Linux/macOS)
└── README.md
```

## Compilar y simular

### Windows
```
simular.bat
```

### Linux / macOS
```bash
chmod +x simular.sh && ./simular.sh
```

### Comandos manuales (desde monociclo_vhdl/)

```bash
ghdl -a --std=08 tb_helpers_pkg.vhd \
  PC/PC.vhd MuxPC/MuxPC.vhd IM/IM.vhd CU/CU.vhd \
  RU/RU.vhd IU/IU.vhd ALU/ALU.vhd BU/BU.vhd DM/DM.vhd \
  monociclo.vhd monociclo_tb.vhd

ghdl -e --std=08 monociclo_tb
ghdl -r --std=08 monociclo_tb --vcd=monociclo_tb.vcd --stop-time=800ns
gtkwave monociclo_tb.vcd
```

## Programa de prueba

| Dir  | Hex        | Mnemónico           | Familia |
|------|------------|---------------------|---------|
| 0x00 | 0x00508113 | ADDI x2, x1, 5     | I       |
| 0x04 | 0x00110113 | ADDI x2, x2, 1     | I       |
| 0x08 | 0x00221133 | ADD  x2, x4, x2    | R       |
| 0x0C | 0x00112023 | SW   x1, 0(x2)     | S       |
| 0x10 | 0x00012103 | LW   x2, 0(x2)     | Load    |
| 0x14 | 0x000817B7 | LUI  x15, 0x81     | U       |
| 0x18 | 0xFEC9FF6F | JAL  x30, -20      | J       |
| 0x1C | 0xFEC08063 | BEQ  x1, x28, -20  | B       |

## Tabla de señales de control (CU)

| Instrucción | RUWr | ALUSrc | ALUOp | BrEn | DmWr | RUDataSrc | ImmSel |
|-------------|:----:|:------:|-------|:----:|:----:|:---------:|:------:|
| Tipo R      |  1   |   0    | funct |  0   |  0   |    00     | I      |
| Tipo I ALU  |  1   |   1    | funct |  0   |  0   |    00     | I      |
| Load        |  1   |   1    | ADD   |  0   |  0   |    01     | I      |
| Store       |  0   |   1    | ADD   |  0   |  1   |    —      | S      |
| Branch      |  0   |   0    | SUB   |  1   |  0   |    —      | B      |
| LUI         |  1   |   1    | PASS  |  0   |  0   |    11     | U      |
| JAL         |  1   |   1    | ADD   |  1   |  0   |    10     | J      |
