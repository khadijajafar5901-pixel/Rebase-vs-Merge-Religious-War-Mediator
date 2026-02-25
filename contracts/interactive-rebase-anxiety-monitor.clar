;; title: interactive-rebase-anxiety-monitor
;; version: 1.0.0
;; summary: Tracks heart rate and anxiety levels during git rebase operations
;; description: This contract monitors stress levels during interactive rebase sessions,
;;              particularly before important demos, to support team mental health.

;; ========== CONSTANTS ==========

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u200))
(define-constant ERR-INVALID-ANXIETY-LEVEL (err u201))
(define-constant ERR-SESSION-NOT-FOUND (err u202))
(define-constant ERR-INVALID-DURATION (err u203))
(define-constant ERR-DEVELOPER-NOT-FOUND (err u204))
(define-constant ERR-SESSION-ALREADY-ACTIVE (err u205))
(define-constant ERR-INVALID-HEART-RATE (err u206))

;; Anxiety level constants
(define-constant ANXIETY-CALM u1)
(define-constant ANXIETY-MILD u2)
(define-constant ANXIETY-MODERATE u3)
(define-constant ANXIETY-HIGH u4)
(define-constant ANXIETY-PANIC u5)

;; Demo proximity constants (blocks until demo)
(define-constant DEMO-PROXIMITY-SAFE u1000)    ;; More than 1000 blocks away
(define-constant DEMO-PROXIMITY-CLOSE u100)    ;; 100-1000 blocks away
(define-constant DEMO-PROXIMITY-IMMINENT u10)  ;; 10-100 blocks away
(define-constant DEMO-PROXIMITY-CRITICAL u1)   ;; Less than 10 blocks away

;; Health thresholds
(define-constant NORMAL-HEART-RATE u80)
(define-constant ELEVATED-HEART-RATE u100)
(define-constant HIGH-HEART-RATE u120)
(define-constant CRITICAL-HEART-RATE u140)

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; ========== DATA VARIABLES ==========

;; Total number of rebase sessions tracked
(define-data-var total-rebase-sessions uint u0)

;; Total anxiety incidents (high or panic level)
(define-data-var total-anxiety-incidents uint u0)

;; Last session ID counter
(define-data-var last-session-id uint u0)

;; System monitoring enabled
(define-data-var monitoring-enabled bool true)

;; Average anxiety level across all sessions
(define-data-var global-avg-anxiety uint u0)

;; ========== DATA MAPS ==========

;; Track individual developer anxiety profiles
(define-map developer-anxiety-profiles
  { developer: principal }
  {
    total-sessions: uint,
    total-anxiety-points: uint,
    highest-anxiety-level: uint,
    avg-session-duration: uint,
    panic-episodes: uint,
    needs-support: bool
  }
)

;; Track individual rebase session details
(define-map rebase-sessions
  { session-id: uint }
  {
    developer: principal,
    start-block: uint,
    end-block: uint,
    duration: uint,
    anxiety-level: uint,
    heart-rate: uint,
    demo-proximity: uint,
    was-successful: bool,
    required-intervention: bool
  }
)

;; Track active sessions
(define-map active-sessions
  { developer: principal }
  { session-id: uint, start-block: uint }
)

;; Track demo events
(define-map demo-schedule
  { demo-id: uint }
  { scheduled-block: uint, description: (string-ascii 100) }
)

;; Track anxiety trends over time
(define-map anxiety-trends
  { developer: principal, week: uint }
  { avg-anxiety: uint, session-count: uint }
)

;; ========== PRIVATE FUNCTIONS ==========

;; Calculate anxiety score based on multiple factors
(define-private (calculate-anxiety-score
    (anxiety-level uint)
    (heart-rate uint)
    (demo-proximity uint)
    (duration uint))
  (let
    (
      (base-score anxiety-level)
      (heart-rate-factor (if (>= heart-rate CRITICAL-HEART-RATE) u3
                            (if (>= heart-rate HIGH-HEART-RATE) u2
                               (if (>= heart-rate ELEVATED-HEART-RATE) u1 u0))))
      (proximity-factor (if (<= demo-proximity DEMO-PROXIMITY-CRITICAL) u5
                           (if (<= demo-proximity DEMO-PROXIMITY-IMMINENT) u3
                              (if (<= demo-proximity DEMO-PROXIMITY-CLOSE) u2 u1))))
      (duration-factor (if (> duration u100) u2 u1))
    )
    (* (* (* base-score (+ u1 heart-rate-factor)) (+ u1 proximity-factor)) duration-factor)
  )
)

;; Update developer profile statistics
(define-private (update-developer-profile
    (developer principal)
    (anxiety-level uint)
    (duration uint))
  (let
    (
      (current-profile (default-to
        { total-sessions: u0, total-anxiety-points: u0, highest-anxiety-level: u0, 
          avg-session-duration: u0, panic-episodes: u0, needs-support: false }
        (map-get? developer-anxiety-profiles { developer: developer })
      ))
      (new-total-sessions (+ (get total-sessions current-profile) u1))
      (new-panic-episodes (if (>= anxiety-level ANXIETY-PANIC)
                             (+ (get panic-episodes current-profile) u1)
                             (get panic-episodes current-profile)))
    )
    (map-set developer-anxiety-profiles
      { developer: developer }
      {
        total-sessions: new-total-sessions,
        total-anxiety-points: (+ (get total-anxiety-points current-profile) anxiety-level),
        highest-anxiety-level: (if (> anxiety-level (get highest-anxiety-level current-profile))
                                  anxiety-level
                                  (get highest-anxiety-level current-profile)),
        avg-session-duration: (/ (+ (* (get avg-session-duration current-profile) 
                                       (get total-sessions current-profile)) duration)
                                 new-total-sessions),
        panic-episodes: new-panic-episodes,
        needs-support: (>= new-panic-episodes u3)
      }
    )
    true
  )
)

;; ========== PUBLIC FUNCTIONS ==========

;; Start a new rebase session
(define-public (start-rebase-session)
  (let
    (
      (developer tx-sender)
      (session-id (+ (var-get last-session-id) u1))
    )
    (asserts! (var-get monitoring-enabled) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? active-sessions { developer: developer })) ERR-SESSION-ALREADY-ACTIVE)
    
    (map-set active-sessions
      { developer: developer }
      { session-id: session-id, start-block: stacks-block-height }
    )
    
    (var-set last-session-id session-id)
    (ok session-id)
  )
)

;; End rebase session and record metrics
(define-public (end-rebase-session
    (anxiety-level uint)
    (heart-rate uint)
    (demo-proximity uint)
    (was-successful bool))
  (let
    (
      (developer tx-sender)
      (active-session (unwrap! (map-get? active-sessions { developer: developer }) ERR-SESSION-NOT-FOUND))
      (session-id (get session-id active-session))
      (start-block (get start-block active-session))
      (duration (- stacks-block-height start-block))
      (anxiety-score (calculate-anxiety-score anxiety-level heart-rate demo-proximity duration))
      (required-intervention (or (>= anxiety-level ANXIETY-PANIC) (>= heart-rate CRITICAL-HEART-RATE)))
    )
    ;; Validations
    (asserts! (var-get monitoring-enabled) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= anxiety-level ANXIETY-CALM) (<= anxiety-level ANXIETY-PANIC)) ERR-INVALID-ANXIETY-LEVEL)
    (asserts! (and (>= heart-rate u40) (<= heart-rate u200)) ERR-INVALID-HEART-RATE)
    (asserts! (> duration u0) ERR-INVALID-DURATION)
    
    ;; Record session
    (map-set rebase-sessions
      { session-id: session-id }
      {
        developer: developer,
        start-block: start-block,
        end-block: stacks-block-height,
        duration: duration,
        anxiety-level: anxiety-level,
        heart-rate: heart-rate,
        demo-proximity: demo-proximity,
        was-successful: was-successful,
        required-intervention: required-intervention
      }
    )
    
    ;; Clear active session
    (map-delete active-sessions { developer: developer })
    
    ;; Update statistics
    (update-developer-profile developer anxiety-level duration)
    (var-set total-rebase-sessions (+ (var-get total-rebase-sessions) u1))
    
    (if (>= anxiety-level ANXIETY-HIGH)
      (var-set total-anxiety-incidents (+ (var-get total-anxiety-incidents) u1))
      true
    )
    
    (ok session-id)
  )
)

;; Schedule a demo (for proximity tracking)
(define-public (schedule-demo
    (demo-id uint)
    (scheduled-block uint)
    (description (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set demo-schedule
      { demo-id: demo-id }
      { scheduled-block: scheduled-block, description: description }
    )
    (ok true)
  )
)

;; Toggle monitoring system
(define-public (toggle-monitoring)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set monitoring-enabled (not (var-get monitoring-enabled)))
    (ok (var-get monitoring-enabled))
  )
)

;; ========== READ-ONLY FUNCTIONS ==========

;; Get developer anxiety profile
(define-read-only (get-developer-profile (developer principal))
  (ok (map-get? developer-anxiety-profiles { developer: developer }))
)

;; Get rebase session details
(define-read-only (get-session-details (session-id uint))
  (ok (map-get? rebase-sessions { session-id: session-id }))
)

;; Check if developer has active session
(define-read-only (has-active-session (developer principal))
  (ok (is-some (map-get? active-sessions { developer: developer })))
)

;; Get global monitoring statistics
(define-read-only (get-global-stats)
  (ok {
    total-sessions: (var-get total-rebase-sessions),
    total-anxiety-incidents: (var-get total-anxiety-incidents),
    monitoring-enabled: (var-get monitoring-enabled),
    last-session-id: (var-get last-session-id)
  })
)

;; Get mental health assessment
(define-read-only (get-mental-health-assessment (developer principal))
  (match (map-get? developer-anxiety-profiles { developer: developer })
    profile (ok {
      status: (if (get needs-support profile)
                 "Needs Support - Multiple panic episodes detected"
                 (if (>= (get highest-anxiety-level profile) ANXIETY-HIGH)
                    "At Risk - High anxiety levels observed"
                    (if (>= (get highest-anxiety-level profile) ANXIETY-MODERATE)
                       "Monitor - Moderate anxiety present"
                       "Healthy - Low anxiety levels"))),
      panic-episodes: (get panic-episodes profile),
      avg-duration: (get avg-session-duration profile)
    })
    ERR-DEVELOPER-NOT-FOUND
  )
)

;; Check if developer needs intervention
(define-read-only (needs-intervention (developer principal))
  (match (map-get? developer-anxiety-profiles { developer: developer })
    profile (ok (get needs-support profile))
    (ok false)
  )
)

