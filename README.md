# 2×2 시스톨릭 어레이 가속기 (Systolic Array Accelerator)

SystemVerilog로 2×2 행렬 곱셈 가속기를 설계하고, AXI4-Lite 기반의 레지스터 인터페이스를 통해 입력 행렬을 전달하고 연산 결과를 읽어오는 개인 프로젝트입니다.

현재 RTL 설계 및 시뮬레이션 검증을 진행 중이며, AXI4-Lite 전체 프로토콜 준수 검증과 FPGA 보드 구현은 아직 수행하지 않았습니다.

## 1. 시스템 구조

```mermaid
flowchart LR
    HOST[AXI Master]
    W[AC_AXI_W_Slave]
    CTRL[Systolic_Controller]
    subgraph SA["Systolic_Array_2x2"]
        PE00[PE00] --> PE01[PE01]
        PE00 --> PE10[PE10]
        PE01 --> PE11[PE11]
        PE10 --> PE11
    end
    R[AC_AXI_R_Slave]
    HOST -->|AW / W| W
    W -->|B| HOST
    W -->|REG_A, REG_B, start| CTRL
    CTRL -->|입력 데이터, clear| SA
    CTRL -->|done| R
    SA -->|연산 결과 4개| R
    HOST -->|AR| R
    R -->|R| HOST
```

- **PE / MAC:** 부호 없는 8비트 입력 데이터의 곱셈 및 32비트 누산 연산을 수행합니다.
- **Systolic Array:** 4개의 PE를 2×2 구조로 배치하고 데이터를 인접 PE에 전달합니다.
- **Controller:** FSM을 통해 행렬 원소의 입력 타이밍을 조절(Staggering)합니다.
- **AXI 인터페이스:** 입력 행렬 및 시작 신호를 전달하고, 연산 완료 상태와 결과를 읽습니다.
- **TOP_AXI:** AXI 읽기·쓰기 모듈, Controller, Systolic Array를 통합합니다.

## 2. 레지스터 맵

| 바이트 주소 | 접근 | 기능 |
|---|---|---|
| `0x00` | W | bit 0에 1을 쓰면 연산 시작 |
| `0x04` | W | 입력 행렬 A: `{a11,a10,a01,a00}` |
| `0x08` | W | 입력 행렬 B: `{b11,b10,b01,b00}` |
| `0x0C` | R | 완료 상태 확인 (읽기 완료 시 초기화되며, done 발생 시 해당 신호가 우선) |
| `0x10` | R | 연산 결과 C00 |
| `0x14` | R | 연산 결과 C01 |
| `0x18` | R | 연산 결과 C10 |
| `0x1C` | R | 연산 결과 C11 |

## 3. 시뮬레이션 및 검증

### 테스트벤치 구성

`tb_AXI.sv`에서 AXI 읽기 및 쓰기 Task를 구현하여 가속기 내부 모듈을 직접 제어하는 대신, 최상위 인터페이스를 통해 연산을 검증했습니다.

- 클럭 하강 에지(negedge)에서 입력 신호 구동
- 클럭 상승 에지(posedge)에서 Handshake 확인 및 데이터 샘플링
- 입력 행렬 A, B 쓰기 → 연산 시작 → done 상태 Polling → 결과 레지스터 읽기

### 검증 환경

Icarus Verilog(버전 12.0 devel)를 사용했습니다. 저장소 루트에서 아래 명령어로 실행할 수 있습니다.

```sh
iverilog -g2012 -I rtl -s tb_AXI -o sim.vvp rtl/TOP_AXI.sv rtl/AC_AXI4_W_Slave.sv rtl/AC_AXI4_R_Slave.sv rtl/Systolic_Controller.sv rtl/Systolic_Array_2x2.sv tb/tb_AXI.sv
vvp sim.vvp
```

`Systolic_Array_2x2.sv` 내부에서 `PE.sv`를, `PE.sv` 내부에서 `MAC.sv`를 include하므로 위 명령어에서 두 파일을 별도로 컴파일하지 않습니다.

### 검증 결과

입력 행렬 A, B와 기대 결과 C:

```text
A = [1 2]   B = [5 6]   C = [19 22]
    [3 4]       [7 8]       [43 50]
```

실제 시뮬레이션 출력 (2026-12-22):

```text
done_val=1, result0=19, result1=22, result2=43, result3=50
```

4개의 연산 결과가 직접 계산한 기대값과 일치하는 것을 확인했습니다. 현재 테스트벤치는 결과를 출력하는 방식이며, 자동으로 PASS/FAIL을 판정하는 Self-checking 구조는 아직 구현하지 않았습니다.

이 결과는 단일 입력 행렬 조합에 대한 통합 동작 검증(Smoke Test)이며, 모든 입력 조건의 기능 검증 또는 AXI4-Lite 프로토콜 준수를 보장하지 않습니다.

## 4. 저장소 구성

| 경로 | 내용 |
|---|---|
| `rtl/` | 현재 RTL 설계 코드 |
| `tb/tb_AXI.sv` | AXI 통합 동작 테스트벤치 |
| `archive/tb/` | 초기 검증 단계의 테스트벤치 (현재 빌드 대상이 아니며 인터페이스가 다를 수 있음) |
| `Learning_Log.md` | 설계 및 검증 과정, 학습 내용과 개선 과제 |

## 5. 향후 개선 및 검증 계획

- **자동 검증:** 행렬 곱셈 Reference Model, 응답 검사, Timeout 및 Self-checking Testbench를 구현하고 영행렬·단위행렬·최댓값·반복 연산 등으로 검증 범위를 확대합니다.
- **독립적인 AXI 채널 검증:** 현재 Write 모듈은 IDLE에서 AWREADY와 WREADY를 동시에 활성화하지만 AWVALID와 WVALID가 동시에 활성화된 경우에만 Write를 처리합니다. AW/W 채널의 독립적인 Handshake 및 데이터 저장 구조를 개선합니다.
- **Backpressure 및 연산 타이밍 검증:** RREADY에 따른 읽기 데이터 유지, done과 실제 결과 유효 시점, 반복 연산 및 Reset 동작을 검증합니다. 현재 PE의 누산 레지스터와 출력은 clear로 초기화되며 Reset만으로 완전히 초기화되지는 않습니다.
- **프로토콜 기능 보완:** AXI4-Lite 호환성을 목표로 하는 경우 WSTRB와 오류 응답 처리를 추가합니다.
- **FPGA 구현:** 현재 버전의 FPGA 합성, 타이밍 분석 및 실제 보드 검증은 수행하지 않았습니다.
