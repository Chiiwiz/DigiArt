;; Digital Art Gallery Smart Contract
;; Manage artwork listings with ownership and viewing permissions

;; Constants
(define-constant gallery-curator tx-sender)
(define-constant err-curator-only (err u100))
(define-constant err-artwork-missing (err u101))
(define-constant err-artwork-duplicate (err u102))
(define-constant err-invalid-title (err u103))
(define-constant err-invalid-dimensions (err u104))
(define-constant err-not-authorized (err u105))

;; Data variables
(define-data-var artwork-count uint u0)

;; Map to store artwork information
(define-map gallery-pieces
  { artwork-id: uint }
  {
    artist: principal,
    title: (string-ascii 64),
    dimensions: uint,
    minted-at: uint,
    access-rights: { viewer: principal, can-view: bool }
  }
)

;; Private functions
(define-private (artwork-registered (artwork-id uint))
  (is-some (map-get? gallery-pieces { artwork-id: artwork-id }))
)

;; Public functions
(define-public (mint-artwork (title (string-ascii 64)) (dimensions uint))
  (let
    (
      (artwork-id (+ (var-get artwork-count) u1))
    )
    (asserts! (> (len title) u0) err-invalid-title)
    (asserts! (< (len title) u65) err-invalid-title)
    (asserts! (> dimensions u0) err-invalid-dimensions)
    (asserts! (< dimensions u1000000000) err-invalid-dimensions)
    
    (map-insert gallery-pieces
      { artwork-id: artwork-id }
      {
        artist: tx-sender,
        title: title,
        dimensions: dimensions,
        minted-at: stacks-block-height,
        access-rights: { viewer: tx-sender, can-view: true }
      }
    )
    (var-set artwork-count artwork-id)
    (ok artwork-id)
  )
)

(define-public (modify-artwork (artwork-id uint) (updated-title (string-ascii 64)) (updated-dimensions uint))
  (let
    (
      (piece (unwrap! (map-get? gallery-pieces { artwork-id: artwork-id }) err-artwork-missing))
    )
    (asserts! (artwork-registered artwork-id) err-artwork-missing)
    (asserts! (is-eq (get artist piece) tx-sender) err-not-authorized)
    (asserts! (> (len updated-title) u0) err-invalid-title)
    (asserts! (< (len updated-title) u65) err-invalid-title)
    (asserts! (> updated-dimensions u0) err-invalid-dimensions)
    (asserts! (< updated-dimensions u1000000000) err-invalid-dimensions)
    
    (map-set gallery-pieces
      { artwork-id: artwork-id }
      (merge piece { title: updated-title, dimensions: updated-dimensions })
    )
    (ok true)
  )
)

(define-public (remove-artwork (artwork-id uint))
  (let
    (
      (piece (unwrap! (map-get? gallery-pieces { artwork-id: artwork-id }) err-artwork-missing))
    )
    (asserts! (artwork-registered artwork-id) err-artwork-missing)
    (asserts! (is-eq (get artist piece) tx-sender) err-not-authorized)
    (map-delete gallery-pieces { artwork-id: artwork-id })
    (ok true)
  )
)

(define-public (transfer-artwork (artwork-id uint) (new-artist principal))
  (let
    (
      (piece (unwrap! (map-get? gallery-pieces { artwork-id: artwork-id }) err-artwork-missing))
    )
    (asserts! (artwork-registered artwork-id) err-artwork-missing)
    (asserts! (is-eq (get artist piece) tx-sender) err-not-authorized)
    
    (map-set gallery-pieces
      { artwork-id: artwork-id }
      (merge piece { artist: new-artist })
    )
    (ok true)
  )
)

(define-public (authorize-viewer (artwork-id uint) (can-view bool) (viewer principal))
  (let
    (
      (piece (unwrap! (map-get? gallery-pieces { artwork-id: artwork-id }) err-artwork-missing))
    )
    (asserts! (artwork-registered artwork-id) err-artwork-missing)
    (asserts! (is-eq (get artist piece) tx-sender) err-not-authorized)
    
    (map-set gallery-pieces
      { artwork-id: artwork-id }
      (merge piece { access-rights: { viewer: viewer, can-view: can-view } })
    )
    (ok true)
  )
)

(define-public (revoke-viewer (artwork-id uint) (can-view bool) (viewer principal))
  (let
    (
      (piece (unwrap! (map-get? gallery-pieces { artwork-id: artwork-id }) err-artwork-missing))
    )
    (asserts! (artwork-registered artwork-id) err-artwork-missing)
    (asserts! (is-eq (get artist piece) tx-sender) err-not-authorized)
    
    (map-set gallery-pieces
      { artwork-id: artwork-id }
      (merge piece { access-rights: { viewer: viewer, can-view: can-view } })
    )
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-total-artworks)
  (ok (var-get artwork-count))
)

(define-read-only (get-artwork-details (artwork-id uint))
  (match (map-get? gallery-pieces { artwork-id: artwork-id })
    piece-info (ok piece-info)
    err-artwork-missing
  )
)

(define-private (check-artist-ownership (artwork-id int) (artist principal))
  (match (map-get? gallery-pieces { artwork-id: (to-uint artwork-id) })
    piece-info (is-eq (get artist piece-info) artist)
    false
  )
)

(define-private (get-artwork-dimensions-by-artist (artwork-id int))
  (default-to u0 
    (get dimensions 
      (map-get? gallery-pieces { artwork-id: (to-uint artwork-id) })
    )
  )
)