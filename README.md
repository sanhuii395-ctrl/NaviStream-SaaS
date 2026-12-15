# NaviStream-SaaS
> NMEA 0183/2000 및 AIS 텔레메트리 기반 실시간 선박 충돌 위험 감지·운항 스케줄(ETA) 지연 예측 B2B 해양 SaaS 기획 명세서

## 1. 배경 및 현장 페인포인트 (Pain Points)
* **브릿지 데이터 분절**: 승선 실무(3등항해사 1년) 환경에서 확인한 NMEA/AIS 항해 데이터의 분절 및 수기 관리 비효율 해소
* **인지 부하 및 운항 리스크**: 당직 항해사의 CPA/TCPA 판단 부하 감소 및 계획 스케줄(ETA) 대비 실시간 지연 편차 조기 식별

## 2. 기능 요건 및 비즈니스 임팩트 (PRD)
| 기능 ID | 모듈 / 연관 테이블 | 기능 요건 (What) | 입력·출력 및 예외 조건 | 우선순위 | 비즈니스 임팩트 |
| :--- | :--- | :--- | :--- | :---: | :--- |
| `REQ-01` | AIS 수집 (`AISTelemetry`) | NMEA 0183/2000·AIS 텔레메트리 파싱 | 결측치·패킷 지연 시 재시도 및 로그 기록 | P0 | 데이터 분절 해소로 후속 분석 정합성 확보 |
| `REQ-02` | 선박 마스터 (`Vessels`) | 선박 기본 정보·동적 데이터 매핑 | MMSI 중복·미등록 선박 예외 처리 | P0 | 육상 선대 관리 기준 데이터(Master Data) 구축 |
| `REQ-03` | 충돌 연산 (`CollisionAlerts`) | CPA/TCPA 실시간 연산 및 위험 알림 | 임계치 미만 시 충돌 위험 이벤트 생성 | P0 | 해상 충돌 리스크 및 인적 과실 비용 방어 |
| `REQ-04` | 운항 스케줄 (`VesselSchedules` + `AISTelemetry`) | 계획 기항지·ETA 대비 실시간 AIS 지연 감지 | 잔여 거리·선속 기반 ETA 재산출, 편차 임계치 초과 시 지연 알림 (`AIS_LOST` 예외 처리) | P1 | 물류 지연·항만 혼잡 사전 예측으로 납기·운영 비용 리스크 방어 |

## 3. DB 스키마 및 핵심 쿼리 (`schema.sql`)
* **마스터 기준**: `Vessels` (`vessel_id` PK) ➔ `AISTelemetry`, `CollisionAlerts`, `VesselSchedules`가 `1:N` 외래키(`FK`)로 참조
* **신규 `VesselSchedules` 주요 컬럼**: `schedule_id(PK)`, `vessel_id(FK)`, `voyage_no`, `port_call_seq`, `port_code`, `planned_eta`, `predicted_eta`, `actual_ata`, `delay_minutes`, `schedule_status`, `updated_at`
* 상세 DDL 및 지연·위험 선박 필터링 쿼리는 [`schema.sql`](./schema.sql) 참조

## 4. 백로그 및 API 검증 시나리오 (Agile / QA)
| 티켓 ID | 연관 요건 | API 엔드포인트 예시 | 검증(Test) 시나리오 & 완료 기준(DoD) | 상태 |
| :--- | :---: | :--- | :--- | :---: |
| `NAVI-01` | `REQ-01` | `POST /api/v1/ais/ingest` | NMEA/AIS 패킷 결측 입력 시 재시도 큐 적재 및 오류 로그 반환 확인 | Done |
| `NAVI-02` | `REQ-03` | `GET /api/v1/alerts/collision` | CPA/TCPA 임계치 미만 선박 필터링 결과 1초 이내 응답 확인 | To Do |
| `NAVI-03` | `REQ-04` | `GET /api/v1/schedules/delayed` | `delay_minutes >= 120` 선박만 추출 및 `AIS_LOST` 상태 분리 검증 | To Do |

## 5. 핵심 검증 지표 (Target KPI)
* **데이터 정합성**: AIS 패킷 누락·재처리 복구율 및 마스터 매핑 오류율
* **운영/안전 효율**: 지연 예상 선박(`delay_minutes >= 120`) 조기 경보 리드타임 및 위험 선박 필터링 API 응답 속도
