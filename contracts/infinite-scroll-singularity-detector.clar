;; title: infinite-scroll-singularity-detector
;; version: 1.0.0
;; summary: Alerts when you've hit content indistinguishable from the last 50 posts
;; description: Tracks scrolling patterns and identifies repetitive content consumption

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-params (err u102))
(define-constant err-session-active (err u103))
(define-constant err-no-active-session (err u104))
(define-constant max-content-history u50)
(define-constant singularity-threshold u40)

;; Data Variables
(define-data-var total-sessions uint u0)
(define-data-var total-singularities-detected uint u0)
(define-data-var global-alert-enabled bool true)

;; Data Maps
(define-map user-sessions
  principal
  {
    session-id: uint,
    start-time: uint,
    end-time: uint,
    total-scrolls: uint,
    unique-content: uint,
    repetitive-content: uint,
    is-active: bool,
    singularity-reached: bool
  }
)

(define-map session-content-tracking
  { user: principal, session-id: uint }
  {
    content-ids: (list 50 uint),
    similarity-scores: (list 50 uint),
    last-update: uint
  }
)

(define-map user-statistics
  principal
  {
    total-sessions: uint,
    total-scrolls: uint,
    singularities-hit: uint,
    average-session-length: uint,
    last-session-time: uint
  }
)

(define-map singularity-alerts
  { user: principal, alert-id: uint }
  {
    session-id: uint,
    timestamp: uint,
    repetition-count: uint,
    alert-message: (string-ascii 256),
    acknowledged: bool
  }
)

(define-map content-fingerprints
  uint
  {
    content-hash: uint,
    view-count: uint,
    first-seen: uint,
    last-seen: uint
  }
)

;; Private Functions

(define-private (calculate-similarity (content-id-a uint) (content-id-b uint))
  (let
    (
      (diff (if (> content-id-a content-id-b)
                (- content-id-a content-id-b)
                (- content-id-b content-id-a)))
    )
    (if (<= diff u10)
        u90
        (if (<= diff u50)
            u50
            u10))
  )
)

(define-private (check-singularity (repetitive-count uint))
  (>= repetitive-count singularity-threshold)
)

(define-private (generate-alert-message (repetition-count uint))
  (if (>= repetition-count u45)
      "CRITICAL: You've seen virtually identical content 45+ times! Time for a break."
      "WARNING: Pattern detected - you're scrolling through repetitive content.")
)

;; Read-Only Functions

(define-read-only (get-user-session (user principal))
  (ok (map-get? user-sessions user))
)

(define-read-only (get-user-statistics (user principal))
  (ok (map-get? user-statistics user))
)

(define-read-only (get-session-content (user principal) (session-id uint))
  (ok (map-get? session-content-tracking { user: user, session-id: session-id }))
)

(define-read-only (get-singularity-alert (user principal) (alert-id uint))
  (ok (map-get? singularity-alerts { user: user, alert-id: alert-id }))
)

(define-read-only (get-global-stats)
  (ok {
    total-sessions: (var-get total-sessions),
    total-singularities: (var-get total-singularities-detected),
    alert-enabled: (var-get global-alert-enabled)
  })
)

(define-read-only (get-content-fingerprint (content-id uint))
  (ok (map-get? content-fingerprints content-id))
)

(define-read-only (is-singularity-detected (user principal))
  (let
    (
      (session (map-get? user-sessions user))
    )
    (ok (get singularity-reached (default-to 
      { session-id: u0, start-time: u0, end-time: u0, total-scrolls: u0, 
        unique-content: u0, repetitive-content: u0, is-active: false, singularity-reached: false } 
      session)))
  )
)

;; Public Functions

(define-public (start-session)
  (let
    (
      (existing-session (map-get? user-sessions tx-sender))
    )
    (if (and (is-some existing-session) (get is-active (unwrap-panic existing-session)))
        err-session-active
        (let
          (
            (new-session-id (+ (var-get total-sessions) u1))
          )
          (map-set user-sessions tx-sender {
            session-id: new-session-id,
            start-time: stacks-block-height,
            end-time: u0,
            total-scrolls: u0,
            unique-content: u0,
            repetitive-content: u0,
            is-active: true,
            singularity-reached: false
          })
          (map-set session-content-tracking { user: tx-sender, session-id: new-session-id } {
            content-ids: (list ),
            similarity-scores: (list ),
            last-update: stacks-block-height
          })
          (var-set total-sessions new-session-id)
          (ok new-session-id)
        )
    )
  )
)

(define-public (record-scroll (content-id uint))
  (let
    (
      (session (unwrap! (map-get? user-sessions tx-sender) err-not-found))
      (session-id (get session-id session))
    )
    (asserts! (get is-active session) err-no-active-session)
    (let
      (
        (new-total-scrolls (+ (get total-scrolls session) u1))
        (current-time stacks-block-height)
      )
      ;; Update content fingerprint
      (map-set content-fingerprints content-id
        (match (map-get? content-fingerprints content-id)
          existing-fp {
            content-hash: (get content-hash existing-fp),
            view-count: (+ (get view-count existing-fp) u1),
            first-seen: (get first-seen existing-fp),
            last-seen: current-time
          }
          {
            content-hash: content-id,
            view-count: u1,
            first-seen: current-time,
            last-seen: current-time
          }
        )
      )
      ;; Update session
      (map-set user-sessions tx-sender (merge session {
        total-scrolls: new-total-scrolls
      }))
      (ok true)
    )
  )
)

(define-public (track-content-similarity (content-id uint) (similarity-score uint))
  (let
    (
      (session (unwrap! (map-get? user-sessions tx-sender) err-not-found))
      (session-id (get session-id session))
    )
    (asserts! (get is-active session) err-no-active-session)
    (asserts! (<= similarity-score u100) err-invalid-params)
    (let
      (
        (is-repetitive (>= similarity-score u80))
        (new-repetitive (if is-repetitive (+ (get repetitive-content session) u1) (get repetitive-content session)))
        (new-unique (if is-repetitive (get unique-content session) (+ (get unique-content session) u1)))
        (singularity (check-singularity new-repetitive))
      )
      ;; Update session with new counts
      (map-set user-sessions tx-sender (merge session {
        unique-content: new-unique,
        repetitive-content: new-repetitive,
        singularity-reached: singularity
      }))
      ;; Create alert if singularity detected
      (if singularity
          (begin
            (var-set total-singularities-detected (+ (var-get total-singularities-detected) u1))
            (map-set singularity-alerts { user: tx-sender, alert-id: session-id } {
              session-id: session-id,
              timestamp: stacks-block-height,
              repetition-count: new-repetitive,
              alert-message: (generate-alert-message new-repetitive),
              acknowledged: false
            })
            (ok { singularity: true, message: "Singularity detected!" })
          )
          (ok { singularity: false, message: "Tracking content" })
      )
    )
  )
)

(define-public (end-session)
  (let
    (
      (session (unwrap! (map-get? user-sessions tx-sender) err-not-found))
    )
    (asserts! (get is-active session) err-no-active-session)
    (let
      (
        (session-duration (- stacks-block-height (get start-time session)))
        (stats (default-to 
          { total-sessions: u0, total-scrolls: u0, singularities-hit: u0, 
            average-session-length: u0, last-session-time: u0 } 
          (map-get? user-statistics tx-sender)))
      )
      ;; Update session to inactive
      (map-set user-sessions tx-sender (merge session {
        is-active: false,
        end-time: stacks-block-height
      }))
      ;; Update user statistics
      (map-set user-statistics tx-sender {
        total-sessions: (+ (get total-sessions stats) u1),
        total-scrolls: (+ (get total-scrolls stats) (get total-scrolls session)),
        singularities-hit: (if (get singularity-reached session) 
                              (+ (get singularities-hit stats) u1) 
                              (get singularities-hit stats)),
        average-session-length: (/ (+ (* (get average-session-length stats) (get total-sessions stats)) session-duration) 
                                   (+ (get total-sessions stats) u1)),
        last-session-time: stacks-block-height
      })
      (ok true)
    )
  )
)

(define-public (acknowledge-alert (alert-id uint))
  (let
    (
      (alert (unwrap! (map-get? singularity-alerts { user: tx-sender, alert-id: alert-id }) err-not-found))
    )
    (map-set singularity-alerts { user: tx-sender, alert-id: alert-id } (merge alert {
      acknowledged: true
    }))
    (ok true)
  )
)

(define-public (toggle-global-alerts)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set global-alert-enabled (not (var-get global-alert-enabled)))
    (ok (var-get global-alert-enabled))
  )
)

