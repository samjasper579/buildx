;; BuildX Supply Ledger Contract
;; Blockchain-based construction material sourcing verification system

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-unauthorized (err u101))
(define-constant err-not-found (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-material-transferred (err u105))
(define-constant err-invalid-status (err u106))
(define-constant err-supplier-not-active (err u107))

;; Data Variables
(define-data-var next-material-id uint u1)
(define-data-var next-transfer-id uint u1)
(define-data-var next-inspection-id uint u1)
(define-data-var next-certification-id uint u1)

;; Data Maps

;; Supplier registry with authorization status
(define-map suppliers
  principal
  {
    name: (string-ascii 100),
    registration-number: (string-ascii 50),
    location: (string-ascii 150),
    contact: (string-ascii 100),
    authorized: bool,
    registered-at: uint,
    total-materials: uint
  }
)

;; Material records with complete sourcing information
(define-map materials
  uint
  {
    material-type: (string-ascii 50),
    supplier: principal,
    origin-location: (string-ascii 150),
    quantity: uint,
    unit: (string-ascii 20),
    batch-number: (string-ascii 50),
    manufacture-date: uint,
    registration-date: uint,
    current-owner: principal,
    status: (string-ascii 20),
    specifications: (string-ascii 200),
    transfer-count: uint
  }
)

;; Material transfer records for chain of custody
(define-map transfers
  uint
  {
    material-id: uint,
    from-party: principal,
    to-party: principal,
    transfer-date: uint,
    location: (string-ascii 150),
    condition: (string-ascii 100),
    transport-method: (string-ascii 50),
    notes: (string-ascii 200)
  }
)

;; Quality inspection records
(define-map inspections
  uint
  {
    material-id: uint,
    inspector: principal,
    inspection-date: uint,
    result: (string-ascii 20),
    quality-score: uint,
    findings: (string-ascii 300),
    compliance-status: (string-ascii 50)
  }
)

;; Certification records for materials
(define-map certifications
  uint
  {
    material-id: uint,
    certification-type: (string-ascii 50),
    issuing-body: (string-ascii 100),
    issue-date: uint,
    expiry-date: uint,
    certificate-number: (string-ascii 50),
    verified: bool
  }
)

;; Mapping from material ID to list of transfer IDs
(define-map material-transfers
  uint
  (list 50 uint)
)

;; Mapping from material ID to list of inspection IDs
(define-map material-inspections
  uint
  (list 20 uint)
)

;; Mapping from material ID to list of certification IDs
(define-map material-certifications
  uint
  (list 10 uint)
)

;; Private Functions

(define-private (is-contract-owner)
  (is-eq tx-sender contract-owner)
)

(define-private (is-authorized-supplier (supplier principal))
  (match (map-get? suppliers supplier)
    supplier-data (get authorized supplier-data)
    false
  )
)

(define-private (append-transfer-to-material (material-id uint) (transfer-id uint))
  (let
    (
      (current-transfers (default-to (list) (map-get? material-transfers material-id)))
    )
    (map-set material-transfers material-id (unwrap-panic (as-max-len? (append current-transfers transfer-id) u50)))
  )
)

(define-private (append-inspection-to-material (material-id uint) (inspection-id uint))
  (let
    (
      (current-inspections (default-to (list) (map-get? material-inspections material-id)))
    )
    (map-set material-inspections material-id (unwrap-panic (as-max-len? (append current-inspections inspection-id) u20)))
  )
)

(define-private (append-certification-to-material (material-id uint) (certification-id uint))
  (let
    (
      (current-certifications (default-to (list) (map-get? material-certifications material-id)))
    )
    (map-set material-certifications material-id (unwrap-panic (as-max-len? (append current-certifications certification-id) u10)))
  )
)

;; Public Functions

;; Register a new supplier to the system
(define-public (register-supplier 
  (supplier principal)
  (name (string-ascii 100))
  (registration-number (string-ascii 50))
  (location (string-ascii 150))
  (contact (string-ascii 100))
)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-none (map-get? suppliers supplier)) err-already-exists)
    (ok (map-set suppliers supplier {
      name: name,
      registration-number: registration-number,
      location: location,
      contact: contact,
      authorized: true,
      registered-at: stacks-block-height,
      total-materials: u0
    }))
  )
)

;; Revoke supplier authorization
(define-public (revoke-supplier (supplier principal))
  (let
    (
      (supplier-data (unwrap! (map-get? suppliers supplier) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set suppliers supplier (merge supplier-data { authorized: false })))
  )
)

;; Reactivate supplier authorization
(define-public (reactivate-supplier (supplier principal))
  (let
    (
      (supplier-data (unwrap! (map-get? suppliers supplier) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set suppliers supplier (merge supplier-data { authorized: true })))
  )
)

;; Register new material batch with complete sourcing details
(define-public (register-material
  (material-type (string-ascii 50))
  (origin-location (string-ascii 150))
  (quantity uint)
  (unit (string-ascii 20))
  (batch-number (string-ascii 50))
  (manufacture-date uint)
  (specifications (string-ascii 200))
)
  (let
    (
      (material-id (var-get next-material-id))
      (supplier-data (unwrap! (map-get? suppliers tx-sender) err-unauthorized))
    )
    (asserts! (get authorized supplier-data) err-supplier-not-active)
    (asserts! (> quantity u0) err-invalid-input)
    (map-set materials material-id {
      material-type: material-type,
      supplier: tx-sender,
      origin-location: origin-location,
      quantity: quantity,
      unit: unit,
      batch-number: batch-number,
      manufacture-date: manufacture-date,
      registration-date: stacks-block-height,
      current-owner: tx-sender,
      status: "registered",
      specifications: specifications,
      transfer-count: u0
    })
    (map-set suppliers tx-sender (merge supplier-data { 
      total-materials: (+ (get total-materials supplier-data) u1) 
    }))
    (var-set next-material-id (+ material-id u1))
    (ok material-id)
  )
)

;; Transfer material custody to another party
(define-public (transfer-material
  (material-id uint)
  (to-party principal)
  (location (string-ascii 150))
  (condition (string-ascii 100))
  (transport-method (string-ascii 50))
  (notes (string-ascii 200))
)
  (let
    (
      (material-data (unwrap! (map-get? materials material-id) err-not-found))
      (transfer-id (var-get next-transfer-id))
    )
    (asserts! (is-eq tx-sender (get current-owner material-data)) err-unauthorized)
    (asserts! (not (is-eq tx-sender to-party)) err-invalid-input)
    (map-set transfers transfer-id {
      material-id: material-id,
      from-party: tx-sender,
      to-party: to-party,
      transfer-date: stacks-block-height,
      location: location,
      condition: condition,
      transport-method: transport-method,
      notes: notes
    })
    (map-set materials material-id (merge material-data {
      current-owner: to-party,
      status: "in-transit",
      transfer-count: (+ (get transfer-count material-data) u1)
    }))
    (append-transfer-to-material material-id transfer-id)
    (var-set next-transfer-id (+ transfer-id u1))
    (ok transfer-id)
  )
)

;; Confirm material receipt and update status
(define-public (confirm-material-receipt (material-id uint))
  (let
    (
      (material-data (unwrap! (map-get? materials material-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get current-owner material-data)) err-unauthorized)
    (asserts! (is-eq (get status material-data) "in-transit") err-invalid-status)
    (ok (map-set materials material-id (merge material-data { status: "delivered" })))
  )
)

;; Record quality inspection results
(define-public (record-inspection
  (material-id uint)
  (result (string-ascii 20))
  (quality-score uint)
  (findings (string-ascii 300))
  (compliance-status (string-ascii 50))
)
  (let
    (
      (material-data (unwrap! (map-get? materials material-id) err-not-found))
      (inspection-id (var-get next-inspection-id))
    )
    (asserts! (or (is-contract-owner) (is-eq tx-sender (get current-owner material-data))) err-unauthorized)
    (asserts! (<= quality-score u100) err-invalid-input)
    (map-set inspections inspection-id {
      material-id: material-id,
      inspector: tx-sender,
      inspection-date: stacks-block-height,
      result: result,
      quality-score: quality-score,
      findings: findings,
      compliance-status: compliance-status
    })
    (append-inspection-to-material material-id inspection-id)
    (var-set next-inspection-id (+ inspection-id u1))
    (ok inspection-id)
  )
)

;; Add certification to material
(define-public (add-certification
  (material-id uint)
  (certification-type (string-ascii 50))
  (issuing-body (string-ascii 100))
  (issue-date uint)
  (expiry-date uint)
  (certificate-number (string-ascii 50))
)
  (let
    (
      (material-data (unwrap! (map-get? materials material-id) err-not-found))
      (certification-id (var-get next-certification-id))
    )
    (asserts! (or (is-contract-owner) (is-authorized-supplier tx-sender)) err-unauthorized)
    (asserts! (< issue-date expiry-date) err-invalid-input)
    (map-set certifications certification-id {
      material-id: material-id,
      certification-type: certification-type,
      issuing-body: issuing-body,
      issue-date: issue-date,
      expiry-date: expiry-date,
      certificate-number: certificate-number,
      verified: false
    })
    (append-certification-to-material material-id certification-id)
    (var-set next-certification-id (+ certification-id u1))
    (ok certification-id)
  )
)

;; Verify certification authenticity
(define-public (verify-certification (certification-id uint))
  (let
    (
      (cert-data (unwrap! (map-get? certifications certification-id) err-not-found))
    )
    (asserts! (is-contract-owner) err-owner-only)
    (ok (map-set certifications certification-id (merge cert-data { verified: true })))
  )
)

;; Update material status
(define-public (update-material-status (material-id uint) (new-status (string-ascii 20)))
  (let
    (
      (material-data (unwrap! (map-get? materials material-id) err-not-found))
    )
    (asserts! (is-eq tx-sender (get current-owner material-data)) err-unauthorized)
    (ok (map-set materials material-id (merge material-data { status: new-status })))
  )
)

;; Read-Only Functions

;; Get complete material details
(define-read-only (get-material-details (material-id uint))
  (map-get? materials material-id)
)

;; Get supplier information
(define-read-only (get-supplier-info (supplier principal))
  (map-get? suppliers supplier)
)

;; Get transfer details
(define-read-only (get-transfer-details (transfer-id uint))
  (map-get? transfers transfer-id)
)

;; Get inspection details
(define-read-only (get-inspection-details (inspection-id uint))
  (map-get? inspections inspection-id)
)

;; Get certification details
(define-read-only (get-certification-details (certification-id uint))
  (map-get? certifications certification-id)
)

;; Get all transfer IDs for a material
(define-read-only (get-material-transfer-history (material-id uint))
  (default-to (list) (map-get? material-transfers material-id))
)

;; Get all inspection IDs for a material
(define-read-only (get-material-inspection-history (material-id uint))
  (default-to (list) (map-get? material-inspections material-id))
)

;; Get all certification IDs for a material
(define-read-only (get-material-certification-list (material-id uint))
  (default-to (list) (map-get? material-certifications material-id))
)

;; Verify if material exists
(define-read-only (material-exists (material-id uint))
  (is-some (map-get? materials material-id))
)

;; Verify if supplier is authorized
(define-read-only (is-supplier-authorized (supplier principal))
  (is-authorized-supplier supplier)
)

;; Get current owner of material
(define-read-only (get-material-owner (material-id uint))
  (match (map-get? materials material-id)
    material-data (some (get current-owner material-data))
    none
  )
)

;; Get material origin location
(define-read-only (get-material-origin (material-id uint))
  (match (map-get? materials material-id)
    material-data (some {
      origin: (get origin-location material-data),
      supplier: (get supplier material-data),
      manufacture-date: (get manufacture-date material-data)
    })
    none
  )
)

;; Get material current status
(define-read-only (get-material-status (material-id uint))
  (match (map-get? materials material-id)
    material-data (some (get status material-data))
    none
  )
)

;; Get total number of materials registered
(define-read-only (get-total-materials)
  (- (var-get next-material-id) u1)
)

;; Get total number of transfers recorded
(define-read-only (get-total-transfers)
  (- (var-get next-transfer-id) u1)
)

;; Get total number of inspections performed
(define-read-only (get-total-inspections)
  (- (var-get next-inspection-id) u1)
)

;; Get total number of certifications issued
(define-read-only (get-total-certifications)
  (- (var-get next-certification-id) u1)
)

;; title: supply-ledger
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

