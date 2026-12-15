-- ==========================================
-- 1. 기존 코어 스키마 (Vessels, AISTelemetry, CollisionAlerts)
-- ==========================================
-- [기존 작성해 둔 Vessels / AISTelemetry / CollisionAlerts CREATE TABLE 및 위험 선박 필터링 쿼리를 이 위치에 붙여넣기]


-- ==========================================
-- 2. 운항 스케줄 및 지연 감지 스키마 (REQ-04)
-- ==========================================
CREATE TABLE VesselSchedules (
    schedule_id      BIGINT PRIMARY KEY,
    vessel_id        BIGINT NOT NULL,
    voyage_no        VARCHAR(20) NOT NULL,
    port_call_seq    INT NOT NULL,
    port_code        VARCHAR(10) NOT NULL,
    planned_eta      TIMESTAMP NOT NULL,
    predicted_eta    TIMESTAMP,
    actual_ata       TIMESTAMP,
    delay_minutes    INT DEFAULT 0,
    schedule_status  VARCHAR(20) NOT NULL CHECK (schedule_status IN ('ON_TIME', 'DELAYED', 'ARRIVED', 'AIS_LOST')),
    updated_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_schedules_vessel FOREIGN KEY (vessel_id) REFERENCES Vessels(vessel_id),
    CONSTRAINT uq_voyage_seq UNIQUE (vessel_id, voyage_no, port_call_seq)
);

-- 계획 대비 2시간(120분) 이상 지연 예상 선박 필터링 쿼리
SELECT 
    v.vessel_id,
    s.voyage_no,
    s.port_code,
    s.planned_eta,
    s.predicted_eta,
    s.delay_minutes,
    s.schedule_status
FROM VesselSchedules s
JOIN Vessels v ON s.vessel_id = v.vessel_id
WHERE s.actual_ata IS NULL
  AND s.delay_minutes >= 120
ORDER BY s.delay_minutes DESC;
