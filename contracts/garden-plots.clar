;; Urban Community Garden Token Management System
;; A smart contract for managing garden plots as tokens with harvest revenue sharing

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-plot (err u103))
(define-constant err-invalid-amount (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-insufficient-balance (err u106))
(define-constant err-invalid-status (err u107))
(define-constant err-transfer-failed (err u108))
(define-constant err-invalid-dimensions (err u109))
(define-constant err-invalid-quality (err u110))

;; Data Variables
(define-data-var admin principal contract-owner)
(define-data-var total-plots uint u0)
(define-data-var total-harvests uint u0)
(define-data-var total-revenue uint u0)
(define-data-var active-plots uint u0)

;; Data Maps

;; Plot information storage
(define-map plots
  { plot-id: uint }
  {
    owner: principal,
    length: uint,
    width: uint,
    location: (string-ascii 50),
    soil-quality: uint,
    status: (string-ascii 20),
    registered-at: uint,
    last-harvest: uint,
    total-yield: uint
  }
)

;; Track plot ownership by address
(define-map plot-ownership
  { owner: principal, plot-id: uint }
  { owned: bool }
)

;; Proceeds accumulated for each holder
(define-map holder-proceeds
  { holder: principal }
  { balance: uint, total-claimed: uint, last-claim: uint }
)

;; Harvest event records
(define-map harvest-records
  { harvest-id: uint }
  {
    plot-id: uint,
    crop-type: (string-ascii 30),
    quantity: uint,
    revenue: uint,
    harvested-at: uint,
    distributed-to: uint
  }
)

;; Plot activity tracking
(define-map plot-activity
  { plot-id: uint }
  {
    harvest-count: uint,
    total-revenue: uint,
    last-activity: uint
  }
)

;; User statistics
(define-map user-stats
  { user: principal }
  {
    plots-owned: uint,
    total-proceeds: uint,
    harvests-participated: uint
  }
)

;; Read-only functions

(define-read-only (get-admin)
  (var-get admin)
)

(define-read-only (get-total-plots)
  (var-get total-plots)
)

(define-read-only (get-total-harvests)
  (var-get total-harvests)
)

(define-read-only (get-total-revenue)
  (var-get total-revenue)
)

(define-read-only (get-active-plots)
  (var-get active-plots)
)

(define-read-only (get-plot-details (plot-id uint))
  (map-get? plots { plot-id: plot-id })
)

(define-read-only (get-plot-owner (plot-id uint))
  (match (map-get? plots { plot-id: plot-id })
    plot (ok (get owner plot))
    err-not-found
  )
)

(define-read-only (is-plot-owner (plot-id uint) (address principal))
  (match (map-get? plots { plot-id: plot-id })
    plot (ok (is-eq (get owner plot) address))
    err-not-found
  )
)

(define-read-only (get-holder-balance (holder principal))
  (match (map-get? holder-proceeds { holder: holder })
    proceeds (ok (get balance proceeds))
    (ok u0)
  )
)

(define-read-only (get-holder-info (holder principal))
  (map-get? holder-proceeds { holder: holder })
)

(define-read-only (get-harvest-details (harvest-id uint))
  (map-get? harvest-records { harvest-id: harvest-id })
)

(define-read-only (get-plot-activity (plot-id uint))
  (map-get? plot-activity { plot-id: plot-id })
)

(define-read-only (get-user-stats (user principal))
  (map-get? user-stats { user: user })
)

(define-read-only (calculate-plot-area (plot-id uint))
  (match (map-get? plots { plot-id: plot-id })
    plot (ok (* (get length plot) (get width plot)))
    err-not-found
  )
)

(define-read-only (get-plot-status (plot-id uint))
  (match (map-get? plots { plot-id: plot-id })
    plot (ok (get status plot))
    err-not-found
  )
)

;; Private helper functions

(define-private (update-user-plot-count (user principal) (increment bool))
  (let
    (
      (current-stats (default-to 
        { plots-owned: u0, total-proceeds: u0, harvests-participated: u0 }
        (map-get? user-stats { user: user })
      ))
      (current-count (get plots-owned current-stats))
      (new-count (if increment (+ current-count u1) (- current-count u1)))
    )
    (map-set user-stats
      { user: user }
      (merge current-stats { plots-owned: new-count })
    )
  )
)

(define-private (update-holder-proceeds (holder principal) (amount uint))
  (let
    (
      (current-proceeds (default-to 
        { balance: u0, total-claimed: u0, last-claim: u0 }
        (map-get? holder-proceeds { holder: holder })
      ))
      (new-balance (+ (get balance current-proceeds) amount))
    )
    (map-set holder-proceeds
      { holder: holder }
      (merge current-proceeds { balance: new-balance })
    )
  )
)

(define-private (update-plot-activity (plot-id uint) (revenue uint))
  (let
    (
      (current-activity (default-to 
        { harvest-count: u0, total-revenue: u0, last-activity: u0 }
        (map-get? plot-activity { plot-id: plot-id })
      ))
      (new-count (+ (get harvest-count current-activity) u1))
      (new-revenue (+ (get total-revenue current-activity) revenue))
      (current-height stacks-block-height)
    )
    (map-set plot-activity
      { plot-id: plot-id }
      {
        harvest-count: new-count,
        total-revenue: new-revenue,
        last-activity: current-height
      }
    )
  )
)

;; Public functions

(define-public (register-plot 
  (length uint) 
  (width uint) 
  (location (string-ascii 50)) 
  (soil-quality uint)
  (initial-owner principal)
  (initial-status (string-ascii 20))
)
  (let
    (
      (new-plot-id (+ (var-get total-plots) u1))
    )
    (asserts! (is-eq tx-sender (var-get admin)) err-owner-only)
    (asserts! (and (> length u0) (> width u0)) err-invalid-dimensions)
    (asserts! (and (>= soil-quality u1) (<= soil-quality u10)) err-invalid-quality)
    (asserts! (is-none (map-get? plots { plot-id: new-plot-id })) err-already-exists)
    
    (map-set plots
      { plot-id: new-plot-id }
      {
        owner: initial-owner,
        length: length,
        width: width,
        location: location,
        soil-quality: soil-quality,
        status: initial-status,
        registered-at: stacks-block-height,
        last-harvest: u0,
        total-yield: u0
      }
    )
    
    (map-set plot-ownership
      { owner: initial-owner, plot-id: new-plot-id }
      { owned: true }
    )
    
    (var-set total-plots new-plot-id)
    (var-set active-plots (+ (var-get active-plots) u1))
    (update-user-plot-count initial-owner true)
    
    (ok new-plot-id)
  )
)

(define-public (update-plot-status (plot-id uint) (new-status (string-ascii 20)))
  (let
    (
      (plot (unwrap! (map-get? plots { plot-id: plot-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (var-get admin)) err-owner-only)
    
    (map-set plots
      { plot-id: plot-id }
      (merge plot { status: new-status })
    )
    
    (ok true)
  )
)

(define-public (transfer-plot-token (plot-id uint) (recipient principal))
  (let
    (
      (plot (unwrap! (map-get? plots { plot-id: plot-id }) err-not-found))
      (current-owner (get owner plot))
    )
    (asserts! (is-eq tx-sender current-owner) err-unauthorized)
    (asserts! (not (is-eq current-owner recipient)) err-invalid-plot)
    
    ;; Remove ownership from current owner
    (map-delete plot-ownership { owner: current-owner, plot-id: plot-id })
    
    ;; Update plot owner
    (map-set plots
      { plot-id: plot-id }
      (merge plot { owner: recipient })
    )
    
    ;; Add ownership to recipient
    (map-set plot-ownership
      { owner: recipient, plot-id: plot-id }
      { owned: true }
    )
    
    ;; Update user stats
    (update-user-plot-count current-owner false)
    (update-user-plot-count recipient true)
    
    (ok true)
  )
)

(define-public (record-harvest 
  (plot-id uint) 
  (crop-type (string-ascii 30)) 
  (quantity uint) 
  (revenue uint)
)
  (let
    (
      (harvest-id (+ (var-get total-harvests) u1))
      (plot (unwrap! (map-get? plots { plot-id: plot-id }) err-not-found))
      (active-count (var-get active-plots))
      (share-per-plot (if (> active-count u0) (/ revenue active-count) u0))
    )
    (asserts! (is-eq tx-sender (var-get admin)) err-owner-only)
    (asserts! (> quantity u0) err-invalid-amount)
    (asserts! (> revenue u0) err-invalid-amount)
    
    ;; Record harvest
    (map-set harvest-records
      { harvest-id: harvest-id }
      {
        plot-id: plot-id,
        crop-type: crop-type,
        quantity: quantity,
        revenue: revenue,
        harvested-at: stacks-block-height,
        distributed-to: active-count
      }
    )
    
    ;; Update plot info
    (map-set plots
      { plot-id: plot-id }
      (merge plot 
        { 
          last-harvest: stacks-block-height,
          total-yield: (+ (get total-yield plot) quantity)
        }
      )
    )
    
    ;; Update activity
    (update-plot-activity plot-id revenue)
    
    ;; Update totals
    (var-set total-harvests harvest-id)
    (var-set total-revenue (+ (var-get total-revenue) revenue))
    
    (ok harvest-id)
  )
)

(define-public (distribute-harvest-to-plot (plot-id uint) (amount uint))
  (let
    (
      (plot (unwrap! (map-get? plots { plot-id: plot-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (var-get admin)) err-owner-only)
    (update-holder-proceeds (get owner plot) amount)
    (ok true)
  )
)

(define-public (claim-proceeds)
  (let
    (
      (holder-info (unwrap! (map-get? holder-proceeds { holder: tx-sender }) err-not-found))
      (claimable (get balance holder-info))
    )
    (asserts! (> claimable u0) err-insufficient-balance)
    
    ;; Update holder proceeds
    (map-set holder-proceeds
      { holder: tx-sender }
      {
        balance: u0,
        total-claimed: (+ (get total-claimed holder-info) claimable),
        last-claim: stacks-block-height
      }
    )
    
    ;; Transfer STX to holder
    (match (as-contract (stx-transfer? claimable tx-sender tx-sender))
      success (ok claimable)
      error err-transfer-failed
    )
  )
)

(define-public (transfer-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) err-owner-only)
    (asserts! (not (is-eq new-admin (var-get admin))) err-invalid-plot)
    (var-set admin new-admin)
    (ok true)
  )
)

(define-public (fund-contract (amount uint))
  (begin
    (asserts! (> amount u0) err-invalid-amount)
    (stx-transfer? amount tx-sender (as-contract tx-sender))
  )
)

;; Initialize contract
(begin
  (var-set admin contract-owner)
)

