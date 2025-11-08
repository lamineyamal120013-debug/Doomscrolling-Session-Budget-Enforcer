;; title: bedtime-boundary-negotiation-engine
;; version: 1.0.0
;; summary: Mediates repeated treaties between 'one more reel' and 'functional tomorrow'
;; description: Manages time-based boundaries for social media usage during late-night hours

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-invalid-time (err u202))
(define-constant err-boundary-active (err u203))
(define-constant err-negotiation-denied (err u204))
(define-constant err-quota-exceeded (err u205))
(define-constant max-negotiations-per-night u5)
(define-constant default-bedtime-hour u23)
(define-constant default-wake-hour u7)
(define-constant negotiation-cooldown u10)

;; Data Variables
(define-data-var total-boundaries-set uint u0)
(define-data-var total-negotiations uint u0)
(define-data-var total-overrides uint u0)
(define-data-var system-enabled bool true)

;; Data Maps
(define-map user-boundaries
  principal
  {
    bedtime-hour: uint,
    wake-hour: uint,
    boundary-active: bool,
    strict-mode: bool,
    created-at: uint,
    last-updated: uint
  }
)

(define-map daily-negotiations
  { user: principal, day: uint }
  {
    negotiation-count: uint,
    successful-overrides: uint,
    denied-attempts: uint,
    total-extra-time: uint,
    last-negotiation: uint
  }
)

(define-map negotiation-history
  { user: principal, negotiation-id: uint }
  {
    timestamp: uint,
    requested-minutes: uint,
    granted-minutes: uint,
    reason: (string-ascii 128),
    approved: bool
  }
)

(define-map sleep-health-metrics
  principal
  {
    total-nights-tracked: uint,
    boundaries-respected: uint,
    boundaries-broken: uint,
    average-override-time: uint,
    longest-streak: uint,
    current-streak: uint
  }
)

(define-map user-settings
  principal
  {
    notifications-enabled: bool,
    warning-before-bedtime: uint,
    auto-deny-after-count: uint,
    grace-period-minutes: uint
  }
)

;; Private Functions

(define-private (is-bedtime-hours (current-hour uint) (bedtime uint) (wake uint))
  (if (> bedtime wake)
      (or (>= current-hour bedtime) (< current-hour wake))
      (and (>= current-hour bedtime) (< current-hour wake))
  )
)

(define-private (calculate-granted-time (requested-minutes uint) (negotiation-count uint))
  (if (< negotiation-count u2)
      (/ (* requested-minutes u75) u100)
      (if (< negotiation-count u4)
          (/ (* requested-minutes u50) u100)
          (/ (* requested-minutes u25) u100)
      )
  )
)

(define-private (should-deny-negotiation (negotiation-count uint) (strict-mode bool))
  (or 
    (>= negotiation-count max-negotiations-per-night)
    (and strict-mode (>= negotiation-count u3))
  )
)

(define-private (get-current-day)
  (/ stacks-block-height u144)
)

(define-private (generate-denial-message (count uint))
  (if (>= count max-negotiations-per-night)
      "Maximum negotiations reached. Time for sleep."
      "Negotiation denied. Your future self will thank you.")
)

;; Read-Only Functions

(define-read-only (get-user-boundary (user principal))
  (ok (map-get? user-boundaries user))
)

(define-read-only (get-daily-negotiations (user principal) (day uint))
  (ok (map-get? daily-negotiations { user: user, day: day }))
)

(define-read-only (get-negotiation-record (user principal) (negotiation-id uint))
  (ok (map-get? negotiation-history { user: user, negotiation-id: negotiation-id }))
)

(define-read-only (get-sleep-metrics (user principal))
  (ok (map-get? sleep-health-metrics user))
)

(define-read-only (get-user-settings (user principal))
  (ok (map-get? user-settings user))
)

(define-read-only (get-system-status)
  (ok {
    total-boundaries: (var-get total-boundaries-set),
    total-negotiations: (var-get total-negotiations),
    total-overrides: (var-get total-overrides),
    system-enabled: (var-get system-enabled)
  })
)

(define-read-only (is-currently-bedtime (user principal))
  (let
    (
      (boundary (map-get? user-boundaries user))
      (current-hour (mod stacks-block-height u24))
    )
    (match boundary
      user-boundary
        (ok (and 
          (get boundary-active user-boundary)
          (is-bedtime-hours current-hour (get bedtime-hour user-boundary) (get wake-hour user-boundary))
        ))
      (ok false)
    )
  )
)

(define-read-only (get-remaining-negotiations (user principal))
  (let
    (
      (current-day (get-current-day))
      (negotiations (map-get? daily-negotiations { user: user, day: current-day }))
    )
    (match negotiations
      user-negotiations
        (ok (- max-negotiations-per-night (get negotiation-count user-negotiations)))
      (ok max-negotiations-per-night)
    )
  )
)

;; Public Functions

(define-public (set-boundary (bedtime-hour uint) (wake-hour uint) (strict-mode bool))
  (begin
    (asserts! (and (< bedtime-hour u24) (< wake-hour u24)) err-invalid-time)
    (asserts! (not (is-eq bedtime-hour wake-hour)) err-invalid-time)
    (map-set user-boundaries tx-sender {
      bedtime-hour: bedtime-hour,
      wake-hour: wake-hour,
      boundary-active: true,
      strict-mode: strict-mode,
      created-at: stacks-block-height,
      last-updated: stacks-block-height
    })
    (map-set user-settings tx-sender
      (default-to 
        { notifications-enabled: true, warning-before-bedtime: u30, 
          auto-deny-after-count: u4, grace-period-minutes: u15 }
        (map-get? user-settings tx-sender)
      )
    )
    (var-set total-boundaries-set (+ (var-get total-boundaries-set) u1))
    (ok true)
  )
)

(define-public (negotiate-extension (requested-minutes uint) (reason (string-ascii 128)))
  (let
    (
      (boundary (unwrap! (map-get? user-boundaries tx-sender) err-not-found))
      (current-day (get-current-day))
      (current-hour (mod stacks-block-height u24))
      (negotiations (default-to 
        { negotiation-count: u0, successful-overrides: u0, denied-attempts: u0, 
          total-extra-time: u0, last-negotiation: u0 }
        (map-get? daily-negotiations { user: tx-sender, day: current-day })
      ))
    )
    (asserts! (get boundary-active boundary) err-not-found)
    (asserts! (> requested-minutes u0) err-invalid-time)
    (asserts! (<= requested-minutes u60) err-invalid-time)
    (let
      (
        (negotiation-count (get negotiation-count negotiations))
        (should-deny (should-deny-negotiation negotiation-count (get strict-mode boundary)))
        (granted-time (if should-deny u0 (calculate-granted-time requested-minutes negotiation-count)))
        (negotiation-id (+ (var-get total-negotiations) u1))
      )
      (if should-deny
          (begin
            ;; Update negotiations with denied attempt
            (map-set daily-negotiations { user: tx-sender, day: current-day } (merge negotiations {
              negotiation-count: (+ negotiation-count u1),
              denied-attempts: (+ (get denied-attempts negotiations) u1),
              last-negotiation: stacks-block-height
            }))
            ;; Record negotiation history
            (map-set negotiation-history { user: tx-sender, negotiation-id: negotiation-id } {
              timestamp: stacks-block-height,
              requested-minutes: requested-minutes,
              granted-minutes: u0,
              reason: reason,
              approved: false
            })
            (var-set total-negotiations negotiation-id)
            err-negotiation-denied
          )
          (begin
            ;; Update negotiations with successful override
            (map-set daily-negotiations { user: tx-sender, day: current-day } (merge negotiations {
              negotiation-count: (+ negotiation-count u1),
              successful-overrides: (+ (get successful-overrides negotiations) u1),
              total-extra-time: (+ (get total-extra-time negotiations) granted-time),
              last-negotiation: stacks-block-height
            }))
            ;; Record negotiation history
            (map-set negotiation-history { user: tx-sender, negotiation-id: negotiation-id } {
              timestamp: stacks-block-height,
              requested-minutes: requested-minutes,
              granted-minutes: granted-time,
              reason: reason,
              approved: true
            })
            (var-set total-negotiations negotiation-id)
            (var-set total-overrides (+ (var-get total-overrides) u1))
            (ok granted-time)
          )
      )
    )
  )
)

(define-public (update-boundary (bedtime-hour uint) (wake-hour uint))
  (let
    (
      (boundary (unwrap! (map-get? user-boundaries tx-sender) err-not-found))
    )
    (asserts! (and (< bedtime-hour u24) (< wake-hour u24)) err-invalid-time)
    (asserts! (not (is-eq bedtime-hour wake-hour)) err-invalid-time)
    (map-set user-boundaries tx-sender (merge boundary {
      bedtime-hour: bedtime-hour,
      wake-hour: wake-hour,
      last-updated: stacks-block-height
    }))
    (ok true)
  )
)

(define-public (toggle-boundary)
  (let
    (
      (boundary (unwrap! (map-get? user-boundaries tx-sender) err-not-found))
    )
    (map-set user-boundaries tx-sender (merge boundary {
      boundary-active: (not (get boundary-active boundary)),
      last-updated: stacks-block-height
    }))
    (ok (not (get boundary-active boundary)))
  )
)

(define-public (record-sleep-compliance (respected bool))
  (let
    (
      (metrics (default-to 
        { total-nights-tracked: u0, boundaries-respected: u0, boundaries-broken: u0, 
          average-override-time: u0, longest-streak: u0, current-streak: u0 }
        (map-get? sleep-health-metrics tx-sender)
      ))
      (new-streak (if respected (+ (get current-streak metrics) u1) u0))
      (new-longest (if (> new-streak (get longest-streak metrics)) new-streak (get longest-streak metrics)))
    )
    (map-set sleep-health-metrics tx-sender {
      total-nights-tracked: (+ (get total-nights-tracked metrics) u1),
      boundaries-respected: (if respected (+ (get boundaries-respected metrics) u1) (get boundaries-respected metrics)),
      boundaries-broken: (if respected (get boundaries-broken metrics) (+ (get boundaries-broken metrics) u1)),
      average-override-time: (get average-override-time metrics),
      longest-streak: new-longest,
      current-streak: new-streak
    })
    (ok true)
  )
)

(define-public (update-settings (notifications bool) (warning-minutes uint) (auto-deny-count uint))
  (begin
    (asserts! (<= warning-minutes u120) err-invalid-time)
    (asserts! (<= auto-deny-count max-negotiations-per-night) err-invalid-time)
    (map-set user-settings tx-sender {
      notifications-enabled: notifications,
      warning-before-bedtime: warning-minutes,
      auto-deny-after-count: auto-deny-count,
      grace-period-minutes: u15
    })
    (ok true)
  )
)

(define-public (toggle-strict-mode)
  (let
    (
      (boundary (unwrap! (map-get? user-boundaries tx-sender) err-not-found))
    )
    (map-set user-boundaries tx-sender (merge boundary {
      strict-mode: (not (get strict-mode boundary)),
      last-updated: stacks-block-height
    }))
    (ok (not (get strict-mode boundary)))
  )
)

(define-public (toggle-system (enabled bool))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set system-enabled enabled)
    (ok enabled)
  )
)

