;; title: merge-commit-shame-detector
;; version: 1.0.0
;; summary: Tracks and analyzes embarrassing merge commits from panicked merging sessions
;; description: This contract identifies "Merge branch main into main" type commits,
;;              calculates shame scores, and provides analytics for team improvement.

;; ========== CONSTANTS ==========

;; Error codes
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-DEVELOPER-NOT-FOUND (err u101))
(define-constant ERR-INVALID-SHAME-LEVEL (err u102))
(define-constant ERR-COMMIT-ALREADY-RECORDED (err u103))
(define-constant ERR-NO-DATA (err u104))
(define-constant ERR-INVALID-INPUT (err u105))

;; Shame level thresholds
(define-constant SHAME-LEVEL-LOW u1)
(define-constant SHAME-LEVEL-MEDIUM u2)
(define-constant SHAME-LEVEL-HIGH u3)
(define-constant SHAME-LEVEL-CRITICAL u4)

;; Scoring weights
(define-constant BASE-SHAME-POINTS u10)
(define-constant PANIC-MULTIPLIER u2)
(define-constant WEEKEND-MULTIPLIER u3)
(define-constant PRODUCTION-MULTIPLIER u5)

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; ========== DATA VARIABLES ==========

;; Total number of shame commits tracked
(define-data-var total-shame-commits uint u0)

;; Total shame points across all developers
(define-data-var global-shame-score uint u0)

;; Last commit ID counter
(define-data-var last-commit-id uint u0)

;; Emergency stop switch
(define-data-var contract-paused bool false)

;; ========== DATA MAPS ==========

;; Track individual developer shame records
(define-map developer-shame-records
  { developer: principal }
  {
    total-commits: uint,
    shame-score: uint,
    last-commit-block: uint,
    worst-shame-level: uint,
    is-repeat-offender: bool
  }
)

;; Track individual commit details
(define-map commit-details
  { commit-id: uint }
  {
    developer: principal,
    commit-hash: (string-ascii 40),
    shame-level: uint,
    was-panic: bool,
    was-weekend: bool,
    was-production: bool,
    block-height: uint,
    shame-points: uint
  }
)

;; Track commit hash to prevent duplicates
(define-map commit-registry
  { commit-hash: (string-ascii 40) }
  { recorded: bool }
)

;; Leaderboard tracking (most shameful developers)
(define-map shame-leaderboard
  { rank: uint }
  { developer: principal, shame-score: uint }
)

;; ========== PRIVATE FUNCTIONS ==========

;; Calculate shame points based on commit characteristics
(define-private (calculate-shame-points
    (shame-level uint)
    (was-panic bool)
    (was-weekend bool)
    (was-production bool))
  (let
    (
      (base-points BASE-SHAME-POINTS)
      (level-multiplier shame-level)
      (panic-bonus (if was-panic PANIC-MULTIPLIER u1))
      (weekend-bonus (if was-weekend WEEKEND-MULTIPLIER u1))
      (production-bonus (if was-production PRODUCTION-MULTIPLIER u1))
    )
    (* (* (* (* base-points level-multiplier) panic-bonus) weekend-bonus) production-bonus)
  )
)

;; Update global statistics
(define-private (update-global-stats (points uint))
  (begin
    (var-set total-shame-commits (+ (var-get total-shame-commits) u1))
    (var-set global-shame-score (+ (var-get global-shame-score) points))
    true
  )
)

;; ========== PUBLIC FUNCTIONS ==========

;; Record a new shame commit
(define-public (record-shame-commit
    (commit-hash (string-ascii 40))
    (shame-level uint)
    (was-panic bool)
    (was-weekend bool)
    (was-production bool))
  (let
    (
      (developer tx-sender)
      (commit-id (+ (var-get last-commit-id) u1))
      (shame-points (calculate-shame-points shame-level was-panic was-weekend was-production))
      (current-record (default-to
        { total-commits: u0, shame-score: u0, last-commit-block: u0, worst-shame-level: u0, is-repeat-offender: false }
        (map-get? developer-shame-records { developer: developer })
      ))
    )
    ;; Validations
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= shame-level SHAME-LEVEL-LOW) (<= shame-level SHAME-LEVEL-CRITICAL)) ERR-INVALID-SHAME-LEVEL)
    (asserts! (is-none (map-get? commit-registry { commit-hash: commit-hash })) ERR-COMMIT-ALREADY-RECORDED)
    (asserts! (> (len commit-hash) u0) ERR-INVALID-INPUT)
    
    ;; Store commit details
    (map-set commit-details
      { commit-id: commit-id }
      {
        developer: developer,
        commit-hash: commit-hash,
        shame-level: shame-level,
        was-panic: was-panic,
        was-weekend: was-weekend,
        was-production: was-production,
        block-height: stacks-block-height,
        shame-points: shame-points
      }
    )
    
    ;; Register commit hash
    (map-set commit-registry { commit-hash: commit-hash } { recorded: true })
    
    ;; Update developer record
    (map-set developer-shame-records
      { developer: developer }
      {
        total-commits: (+ (get total-commits current-record) u1),
        shame-score: (+ (get shame-score current-record) shame-points),
        last-commit-block: stacks-block-height,
        worst-shame-level: (if (> shame-level (get worst-shame-level current-record))
                              shame-level
                              (get worst-shame-level current-record)),
        is-repeat-offender: (>= (get total-commits current-record) u3)
      }
    )
    
    ;; Update global stats
    (update-global-stats shame-points)
    (var-set last-commit-id commit-id)
    
    (ok commit-id)
  )
)

;; Reset developer shame record (for redemption arc)
(define-public (reset-developer-record (developer principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? developer-shame-records { developer: developer })) ERR-DEVELOPER-NOT-FOUND)
    
    (map-set developer-shame-records
      { developer: developer }
      { total-commits: u0, shame-score: u0, last-commit-block: u0, worst-shame-level: u0, is-repeat-offender: false }
    )
    (ok true)
  )
)

;; Toggle contract pause state
(define-public (toggle-pause)
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

;; ========== READ-ONLY FUNCTIONS ==========

;; Get developer shame record
(define-read-only (get-developer-record (developer principal))
  (ok (map-get? developer-shame-records { developer: developer }))
)

;; Get commit details by ID
(define-read-only (get-commit-details (commit-id uint))
  (ok (map-get? commit-details { commit-id: commit-id }))
)

;; Check if commit hash already recorded
(define-read-only (is-commit-recorded (commit-hash (string-ascii 40)))
  (ok (is-some (map-get? commit-registry { commit-hash: commit-hash })))
)

;; Get global statistics
(define-read-only (get-global-stats)
  (ok {
    total-commits: (var-get total-shame-commits),
    global-shame-score: (var-get global-shame-score),
    last-commit-id: (var-get last-commit-id),
    is-paused: (var-get contract-paused)
  })
)

;; Check if developer is repeat offender
(define-read-only (is-repeat-offender (developer principal))
  (match (map-get? developer-shame-records { developer: developer })
    record (ok (get is-repeat-offender record))
    (ok false)
  )
)

;; Get shame level assessment
(define-read-only (get-shame-assessment (developer principal))
  (match (map-get? developer-shame-records { developer: developer })
    record (ok {
      assessment: (if (>= (get shame-score record) u500)
                     "Critical - Needs immediate intervention"
                     (if (>= (get shame-score record) u200)
                        "High - Consider git workflow training"
                        (if (>= (get shame-score record) u50)
                           "Medium - Room for improvement"
                           "Low - Acceptable merge hygiene"))),
      score: (get shame-score record)
    })
    ERR-DEVELOPER-NOT-FOUND
  )
)

