# Learning Log

## 2026-12-17–18 — Integrated AXI testbench

- Implemented separate `axi_write` and `axi_read` tasks to exercise register accesses through `TOP_AXI` instead of directly driving the compute core.
- Applied the FIFO testbench timing lesson: drive stimulus at negedge and observe handshake data at posedge; avoid changing stimulus in the same active simulation region as the DUT sampling edge.
- Initialized bus inputs and performed reset before sequencing transactions.
- Wrote packed matrix A and B, issued start, polled done, and read back all four result registers.
- The tasks currently assume simultaneous AW/W acceptance, which matches the smoke-test stimulus but is not a general AXI4-Lite driver.

## 2026-12-22 — Repository baseline and reproduction

- Preserved the original current RTL and `tb_AXI.sv` unchanged; separated earlier testbench snapshots from the active build.
- Compiled the active sources with Icarus Verilog 12.0 (devel) and executed `vvp` (see README for command).
- Observed `done_val=1, result0=19, result1=22, result2=43, result3=50`; matches the expected 2×2 multiplication result for A=[[1,2],[3,4]], B=[[5,6],[7,8]].
- Icarus emitted its constant-select `always_*` sensitivity warning for the write slave; simulation completed normally.
- This result is a manual comparison of one smoke test. No assertion-based pass/fail, randomized testing, protocol compliance verification, FPGA synthesis, or board validation has been claimed.

### Follow-up

1. Make the integrated TB self-checking with reference results, bounded polling and deterministic failure reporting.
2. Diagnose and support independently timed AW/W transactions, then exercise read/write backpressure.
3. Verify reset, repeated runs, result-valid timing and numerical corner cases.

## 2026-12-22 — Self-checking TB 및 행렬 곱셈 Reference Model

### 직접 구현 및 검증

- FIFO에서 구현한 `check_result()`와 `tb_end()` 패턴을 적용하여 4개의 결과 레지스터를 자동 비교하고 에러 개수에 따라 PASS/FAIL을 판정하도록 개선.
- 기존 `tb_AXI.sv`의 negedge 구동, posedge Handshake 확인 방식과 초기화 코드를 기준으로 유지. 별도 초기 TB의 AXI Task로 되돌리지 않고 검증 기능만 통합.
- 고정 입력 A=`04030201`, B=`08070605`에서 기대 결과 19, 22, 43, 50을 검증하여 PASS 확인. 기대값 일부를 24, 47로 변경했을 때 두 불일치가 검출되고 최종 FAIL 출력 확인.
- 32비트 Packed 입력에서 8비트 행렬 원소 4개를 분리하고, DUT의 FSM이나 연산 타이밍에 의존하지 않는 수학적 Reference Model 구현.
- 동일한 입력 행렬 변수를 AXI 쓰기와 Reference Model에 전달. `$urandom`으로 생성한 단일 행렬 조합을 검증해 기대값과 실제값 4개가 일치하는 것을 확인.
- 입력 행렬의 16진수 값 및 각 기대값/실제값을 출력해 실패 입력을 재현할 수 있도록 개선. Reference Model은 계산만 수행하며 결과 출력과 비교는 별도로 처리.

### 학습 중 발견한 문제와 핵심 개념

| 문제/의문 | 학습한 내용 |
|---|---|
| `!=` 비교 | X/Z가 포함되면 비교 결과도 X가 될 수 있어 if 조건이 실행되지 않을 수 있음. Case inequality(`!==`)로 불일치 검출. |
| 검사 Task를 정의만 하고 PASS 출력 | 실제로 `check_result()`를 호출하지 않은 상태에서 에러 개수만 확인하면 거짓 PASS가 발생할 수 있음. 모든 확인 대상이 실제로 검사되는지 검토 필요. |
| 이전 TB와 최신 TB의 차이 | 이전 버전은 READY가 항상 활성화된다고 가정하고 posedge 부근의 신호 변경으로 Race 가능성이 있음. 하강 에지 구동 및 Handshake 확인을 적용한 최신 TB에 검증 기능 통합. |
| Task 매개변수의 Scope | Task 내부의 input/output 매개변수와 호출하는 모듈의 변수는 별개. 모듈에서 실제 데이터를 선언하고 output 인수를 통해 기대값 반환. |
| 고정 입력에 Reference Model을 적용하는 이유 | 단일 고정 테스트의 검증 범위는 같지만, 입력 변경 시 기대값을 자동 계산하므로 이후 다수 입력 및 랜덤 검증을 가능하게 함. |
| 랜덤 값을 여러 번 실행해도 같은 이유 | 의사 난수는 같은 Seed에서 동일한 순서가 생성될 수 있음. 재현 가능한 검증에 유리하며, 향후 Seed 설정 및 반복 실행 구조를 추가할 예정. |
| 시뮬레이션 출력 가독성 | `%0d`로 불필요한 공백을 제거하고, 실패 입력을 식별할 수 있도록 행렬의 16진수 값과 기대/실제 결과를 출력. |

### 검증 재현 및 범위

```text
Matrix A = 92153524, Matrix B = 40895e81
C00: expected=11905, actual=11905
C01: expected=6776, actual=6776
C10: expected=22711, actual=22711
C11: expected=11318, actual=11318
Errors : 0
Result : PASS
```

- 저장소의 기준선 RTL과 최신 로컬 TB를 조합하여 Icarus Verilog로 재실행: 새로 생성된 VVP 파일이 실행되어 PASS 및 vvp 종료 코드 0 확인.
- 재현 환경에서 Icarus의 constant-select 경고와 컴파일 프로세스 비정상 종료 코드(-1073741819)가 관찰되었으나, 새로 생성된 VVP 파일은 정상 실행됨. 원인은 확인되지 않았으며 자동 실행 환경 구성 시 컴파일 종료 상태 처리 필요.
- 정상/의도적 기대값 불일치 테스트는 비교 로직의 검증이며, RTL 결함 주입에 대한 Mutation Testing은 아직 수행하지 않음.
- 1회 실행당 단일 입력 조합만 검증함. RTL 자체는 변경하지 않았으며 AXI 프로토콜 및 FPGA 보드 검증도 미완료.

### 다음 진행

1. 영행렬, 단위행렬, 최댓값 등 Directed Test와 Timeout 추가.
2. Reset 없는 반복 연산 및 done/결과 타이밍 검증.
3. AW/W 독립 Handshake, B/R Backpressure 조건 검증 및 RTL 개선.
4. 필요 시 Seed를 제어하고 여러 입력 조합을 반복하는 자동 검증으로 확대.

## 2026-12-31 | AXI4-Lite Write 채널 재설계

**진도** · 대화에서 세 순차 블록을 작성하고 검토했다. 저장소 RTL은 기존 IDLE/RESP 버전이다. 수정안 통합과 시뮬레이션은 아직 진행하지 않았다. [복습 문제와 판단 근거](Concept_Log.md)

### 설계를 바꾼 이유

기존 IDLE에서는 AWREADY와 WREADY가 모두 1이지만 AWVALID와 WVALID가 동시에 1일 때만 쓰기를 처리한다. 1번째 에지에서 주소만 받고 4번째 에지에서 데이터만 받으면 각 전달은 성립해도 쓰기와 응답을 놓친다. 기존 TB는 두 VALID를 함께 올려 이 경우를 확인하지 못했다.

### 검토한 수정안

1. AW와 W를 각 핸드셰이크에서 따로 저장한다. 수신 플래그의 반전으로 각 READY를 만든다.
2. `aw_received && w_received && !BVALID`에서 저장한 주소와 데이터를 사용한다. 한 번에 한 건만 처리한다.
3. START는 한 클럭만 발생시킨다. 인덱스 0·1·2는 START·REG_A·REG_B, 나머지는 SLVERR로 응답한다. 상위 주소 별칭과 WSTRB 처리는 별도 과제다.
4. 응답 대기 중 BVALID와 BRESP를 유지한다. B 전달 시 세 레지스터를 각 소유 블록에서 지운다.
5. 통합 시 기존 Write FSM과 중복 구동을 제거한다. Read와 연산 Controller FSM은 유지한다. 등록된 start의 샘플링 시점도 통합 TB에서 확인한다.

### 다음 실습과 판정 기준

먼저 복습 1·2·7번을 풀고 Write 조건을 다시 작성한다. 이후 axi_write를 fork/join으로 분리하고 채널별 지연, 응답 확인, 타임아웃을 추가한다.

| 미실행 항목 | 자극 | 확인할 결과 |
|---|---|---|
| TC01 | AW/W 동시 | 대상 레지스터 한 번 갱신, 응답 한 건 |
| TC02 | AW 3클럭 선행, 수신 뒤 AWADDR 변경 | 저장한 주소에 쓰기 |
| TC03 | W 3클럭 선행, 수신 뒤 WDATA 변경 | 저장한 데이터로 쓰기 |
| TC04 | BREADY 5클럭 지연 | 쓰기 인에이블 1회, 응답 유지, 추가 수신 차단 |
| TC05 | START에 1과 0을 각각 쓰기 | 1일 때만 한 클럭 펄스 |
| TC06 | 0x0C 쓰기 후 응답 지연 | SLVERR 유지, 입력 레지스터 불변, start 비활성 |
| TC07 | 오류 뒤 정상 요청을 리셋 없이 전송 | 응답 순서와 횟수 일치, 정상 요청에서 OKAY 복귀 |

기존 행렬 곱셈 기준선도 다시 실행한다. 문서 검토와 시뮬레이션 PASS를 구분한다.
