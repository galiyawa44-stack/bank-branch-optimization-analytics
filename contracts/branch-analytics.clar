
(define-map branches
  { id: uint }
  { branch-code: (string-ascii 16), location: (string-ascii 64), staff-count: uint, status: (string-ascii 16) }
)

(define-map traffic-data
  { branch-id: uint, date-id: uint }
  { foot-traffic: uint, peak-hours: uint, avg-transaction-time: uint }
)

(define-map staffing-records
  { branch-id: uint, record-id: uint }
  { shifts-scheduled: uint, staffing-level: uint, utilization-rate: uint }
)

(define-map profitability-models
  { branch-id: uint, model-id: uint }
  { daily-revenue: uint, operating-costs: uint, net-margin: uint }
)

(define-data-var branch-count uint u0)
(define-data-var traffic-count uint u0)
(define-data-var staffing-count uint u0)
(define-data-var model-count uint u0)
(define-data-var contract-owner principal tx-sender)

(define-public (register-branch (branch-code (string-ascii 16)) (location (string-ascii 64)) (staff uint))
  (let
    (
      (branch-id (+ (var-get branch-count) u1))
    )
    (map-set branches
      { id: branch-id }
      {
        branch-code: branch-code,
        location: location,
        staff-count: staff,
        status: "active"
      }
    )
    (var-set branch-count branch-id)
    (ok branch-id)
  )
)

(define-public (record-traffic-data (branch-id uint) (foot-traffic uint) (peak-hours uint) (avg-time uint))
  (let
    (
      (date-id (+ (var-get traffic-count) u1))
    )
    (map-set traffic-data
      { branch-id: branch-id, date-id: date-id }
      {
        foot-traffic: foot-traffic,
        peak-hours: peak-hours,
        avg-transaction-time: avg-time
      }
    )
    (var-set traffic-count date-id)
    (ok date-id)
  )
)

(define-public (record-staffing-optimization (branch-id uint) (shifts uint) (utilization uint))
  (let
    (
      (record-id (+ (var-get staffing-count) u1))
    )
    (if (<= utilization u100)
      (begin
        (map-set staffing-records
          { branch-id: branch-id, record-id: record-id }
          {
            shifts-scheduled: shifts,
            staffing-level: shifts,
            utilization-rate: utilization
          }
        )
        (var-set staffing-count record-id)
        (ok record-id)
      )
      (err u1)
    )
  )
)

(define-public (record-profitability-model (branch-id uint) (revenue uint) (costs uint))
  (let
    (
      (model-id (+ (var-get model-count) u1))
      (margin-calc (if (> revenue costs) (- revenue costs) u0))
    )
    (map-set profitability-models
      { branch-id: branch-id, model-id: model-id }
      {
        daily-revenue: revenue,
        operating-costs: costs,
        net-margin: margin-calc
      }
    )
    (var-set model-count model-id)
    (ok model-id)
  )
)

(define-read-only (get-branch (id uint))
  (map-get? branches { id: id })
)

(define-read-only (get-traffic-data (branch-id uint) (date-id uint))
  (map-get? traffic-data { branch-id: branch-id, date-id: date-id })
)

(define-read-only (get-staffing-record (branch-id uint) (record-id uint))
  (map-get? staffing-records { branch-id: branch-id, record-id: record-id })
)

(define-read-only (get-profitability-model (branch-id uint) (model-id uint))
  (map-get? profitability-models { branch-id: branch-id, model-id: model-id })
)

