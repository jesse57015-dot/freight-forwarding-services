;; Shipment Tracker Contract
;; Manages freight forwarding shipments with tracking, customs clearance, and carrier coordination

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-already-exists (err u104))

;; Data Variables
(define-data-var shipment-nonce uint u0)

;; Data Maps
(define-map shipments
    { shipment-id: uint }
    {
        shipper: principal,
        carrier: principal,
        origin: (string-ascii 100),
        destination: (string-ascii 100),
        status: (string-ascii 20),
        customs-cleared: bool,
        created-at: uint,
        updated-at: uint
    }
)

(define-map shipment-owners
    { shipment-id: uint }
    { owner: principal }
)

;; Public Functions

(define-public (create-shipment (carrier principal) (origin (string-ascii 100)) (destination (string-ascii 100)))
    (let
        (
            (shipment-id (var-get shipment-nonce))
        )
        (asserts! (not (is-eq carrier tx-sender)) err-invalid-status)
        (map-set shipments
            { shipment-id: shipment-id }
            {
                shipper: tx-sender,
                carrier: carrier,
                origin: origin,
                destination: destination,
                status: "pending",
                customs-cleared: false,
                created-at: burn-block-height,
                updated-at: burn-block-height
            }
        )
        (map-set shipment-owners
            { shipment-id: shipment-id }
            { owner: tx-sender }
        )
        (var-set shipment-nonce (+ shipment-id u1))
        (ok shipment-id)
    )
)

(define-public (update-shipment-status (shipment-id uint) (new-status (string-ascii 20)))
    (let
        (
            (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found))
        )
        (asserts! (or (is-eq tx-sender (get shipper shipment)) (is-eq tx-sender (get carrier shipment))) err-unauthorized)
        (map-set shipments
            { shipment-id: shipment-id }
            (merge shipment { status: new-status, updated-at: burn-block-height })
        )
        (ok true)
    )
)

(define-public (clear-customs (shipment-id uint))
    (let
        (
            (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set shipments
            { shipment-id: shipment-id }
            (merge shipment { customs-cleared: true, updated-at: burn-block-height })
        )
        (ok true)
    )
)

(define-public (assign-carrier (shipment-id uint) (new-carrier principal))
    (let
        (
            (shipment (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get shipper shipment)) err-unauthorized)
        (map-set shipments
            { shipment-id: shipment-id }
            (merge shipment { carrier: new-carrier, updated-at: burn-block-height })
        )
        (ok true)
    )
)

;; Read-only Functions

(define-read-only (get-shipment (shipment-id uint))
    (ok (map-get? shipments { shipment-id: shipment-id }))
)

(define-read-only (get-shipment-status (shipment-id uint))
    (ok (get status (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found)))
)

(define-read-only (is-customs-cleared (shipment-id uint))
    (ok (get customs-cleared (unwrap! (map-get? shipments { shipment-id: shipment-id }) err-not-found)))
)

(define-read-only (get-total-shipments)
    (ok (var-get shipment-nonce))
)


;; title: shipment-tracker
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

