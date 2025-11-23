;; title: CableVerify
;; version: 1.0.0
;; summary: NFT-based verification system for fiber optic cable segments
;; description: Issues NFTs for fiber optic cable segments, providing on-chain
;;              quality assurance and manufacturing verification.

;; traits
;; Define the SIP-009 NFT trait locally for compatibility
(define-trait nft-trait
    (
        ;; Last token ID, limited to uint range
        (get-last-token-id () (response uint uint))

        ;; URI for metadata associated with the token
        (get-token-uri (uint) (response (optional (string-ascii 256)) uint))

        ;; Owner of a given token identifier
        (get-owner (uint) (response (optional principal) uint))

        ;; Transfer from the sender to a new principal
        (transfer (uint principal principal) (response bool uint))
    )
)

;; token definitions
(define-non-fungible-token cable-segment uint)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-token-exists (err u102))
(define-constant err-token-not-found (err u103))
(define-constant err-not-authorized (err u104))
(define-constant err-invalid-manufacturer (err u105))

;; data vars
(define-data-var last-token-id uint u0)

;; data maps
;; Store cable segment metadata
(define-map cable-metadata
    uint
    {
        manufacturer: principal,
        manufacturing-date: uint,
        cable-type: (string-ascii 50),
        length-meters: uint,
        quality-grade: (string-ascii 20),
        batch-number: (string-ascii 50),
        certification-standard: (string-ascii 50)
    }
)

;; Store quality test results
(define-map quality-tests
    uint
    {
        signal-loss-db: uint,
        tensile-strength: uint,
        temperature-rating: int,
        tested-date: uint,
        inspector: principal,
        passed: bool
    }
)

;; Track authorized manufacturers
(define-map authorized-manufacturers principal bool)

;; Track authorized inspectors
(define-map authorized-inspectors principal bool)

;; public functions

;; Initialize contract by authorizing the deployer as both manufacturer and inspector
(define-public (initialize)
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set authorized-manufacturers contract-owner true)
        (map-set authorized-inspectors contract-owner true)
        (ok true)
    )
)

;; Add authorized manufacturer
(define-public (add-manufacturer (manufacturer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-manufacturers manufacturer true))
    )
)

;; Remove authorized manufacturer
(define-public (remove-manufacturer (manufacturer principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-manufacturers manufacturer))
    )
)

;; Add authorized inspector
(define-public (add-inspector (inspector principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-inspectors inspector true))
    )
)

;; Remove authorized inspector
(define-public (remove-inspector (inspector principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-delete authorized-inspectors inspector))
    )
)

;; Mint a new cable segment NFT
(define-public (mint-cable-segment
    (recipient principal)
    (cable-type (string-ascii 50))
    (length-meters uint)
    (quality-grade (string-ascii 20))
    (batch-number (string-ascii 50))
    (certification-standard (string-ascii 50))
)
    (let
        (
            (token-id (+ (var-get last-token-id) u1))
        )
        (asserts! (is-authorized-manufacturer tx-sender) err-not-authorized)
        (try! (nft-mint? cable-segment token-id recipient))
        (map-set cable-metadata token-id {
            manufacturer: tx-sender,
            manufacturing-date: stacks-block-height,
            cable-type: cable-type,
            length-meters: length-meters,
            quality-grade: quality-grade,
            batch-number: batch-number,
            certification-standard: certification-standard
        })
        (var-set last-token-id token-id)
        (ok token-id)
    )
)

;; Record quality test results
(define-public (record-quality-test
    (token-id uint)
    (signal-loss-db uint)
    (tensile-strength uint)
    (temperature-rating int)
    (passed bool)
)
    (begin
        (asserts! (is-authorized-inspector tx-sender) err-not-authorized)
        (asserts! (is-some (nft-get-owner? cable-segment token-id)) err-token-not-found)
        (ok (map-set quality-tests token-id {
            signal-loss-db: signal-loss-db,
            tensile-strength: tensile-strength,
            temperature-rating: temperature-rating,
            tested-date: stacks-block-height,
            inspector: tx-sender,
            passed: passed
        }))
    )
)

;; Transfer cable segment NFT
(define-public (transfer (token-id uint) (sender principal) (recipient principal))
    (begin
        (asserts! (is-eq tx-sender sender) err-not-token-owner)
        (try! (nft-transfer? cable-segment token-id sender recipient))
        (ok true)
    )
)

;; Burn a cable segment NFT (for decommissioned cables)
(define-public (burn (token-id uint))
    (let
        (
            (owner (unwrap! (nft-get-owner? cable-segment token-id) err-token-not-found))
        )
        (asserts! (is-eq tx-sender owner) err-not-token-owner)
        (try! (nft-burn? cable-segment token-id owner))
        (ok true)
    )
)

;; read only functions

;; Get the last minted token ID
(define-read-only (get-last-token-id)
    (ok (var-get last-token-id))
)

;; Get the owner of a cable segment
(define-read-only (get-owner (token-id uint))
    (ok (nft-get-owner? cable-segment token-id))
)

;; Get cable metadata
(define-read-only (get-cable-metadata (token-id uint))
    (ok (map-get? cable-metadata token-id))
)

;; Get quality test results
(define-read-only (get-quality-test (token-id uint))
    (ok (map-get? quality-tests token-id))
)

;; Check if principal is authorized manufacturer
(define-read-only (is-authorized-manufacturer (manufacturer principal))
    (default-to false (map-get? authorized-manufacturers manufacturer))
)

;; Check if principal is authorized inspector
(define-read-only (is-authorized-inspector (inspector principal))
    (default-to false (map-get? authorized-inspectors inspector))
)

;; Get token URI (required by NFT trait)
(define-read-only (get-token-uri (token-id uint))
    (ok none)
)

;; private functions
;; (none currently needed)
