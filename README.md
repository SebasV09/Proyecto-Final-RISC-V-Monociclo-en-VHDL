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

| Dir  | Hex        | Mnemonico              | Familia | Resultado esperado       |
|------|------------|------------------------|---------|---------------------------|
| 0x00 | 0x000030B7 | LUI  x1, 3             | U       | x1 = 0x00003000          |
| 0x04 | 0x00A00113 | ADDI x2, x0, 10        | I       | x2 = 10                  |
| 0x08 | 0x00700193 | ADDI x3, x0, 7         | I       | x3 = 7                   |
| 0x0C | 0x00310233 | ADD  x4, x2, x3        | R       | x4 = 17                  |
| 0x10 | 0x403102B3 | SUB  x5, x2, x3        | R       | x5 = 3                   |
| 0x14 | 0x00317333 | AND  x6, x2, x3        | R       | x6 = 2                   |
| 0x18 | 0x00402023 | SW   x4, 0(x0)         | S       | MEM[0] = 17              |
| 0x1C | 0x00002383 | LW   x7, 0(x0)         | Load    | x7 = 17                  |
| 0x20 | 0x00721463 | BNE  x4, x7, +8        | B       | NO salta, PC->0x24       |
| 0x24 | 0x06300413 | ADDI x8, x0, 99        | I       | x8 = 99                  |
| 0x28 | 0x00000FEF | JAL  x31, 0            | J       | bucle, x31 = 0x2C        |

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
