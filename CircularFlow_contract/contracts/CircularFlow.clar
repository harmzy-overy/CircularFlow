;; title: CircularFlow
;; version: 1.0.0
;; summary: Circular economy primitives for waste valorization and regenerative material systems
;; description: A smart contract system for tracking material flows, waste streams, and valorization
;;              in circular economy systems. Enables registration of materials, tracking transformations,
;;              and incentivizing regenerative practices.

;; traits
;;

;; token definitions
;;

;; constants
;;
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-status (err u105))
(define-constant err-invalid-category (err u106))

;; Material categories
(define-constant category-organic u1)
(define-constant category-plastic u2)
(define-constant category-metal u3)
(define-constant category-textile u4)
(define-constant category-electronic u5)
(define-constant category-construction u6)

;; Material status
(define-constant status-waste u1)
(define-constant status-processing u2)
(define-constant status-valorized u3)
(define-constant status-regenerated u4)

;; data vars
;;
(define-data-var material-id-nonce uint u0)
(define-data-var transformation-id-nonce uint u0)
(define-data-var total-waste-diverted uint u0)
(define-data-var total-materials-valorized uint u0)

;; data maps
;;

;; Material registry - tracks waste materials and their journey through the circular system
(define-map materials
    { material-id: uint }
    {
        owner: principal,
        category: uint,
        description: (string-ascii 256),
        weight-kg: uint,
        status: uint,
        origin-location: (string-ascii 128),
        created-at: uint,
        updated-at: uint
    }
)

;; Transformation registry - tracks how waste is transformed into valuable materials
(define-map transformations
    { transformation-id: uint }
    {
        input-material-id: uint,
        output-material-id: uint,
        processor: principal,
        transformation-type: (string-ascii 64),
        energy-used-kwh: uint,
        carbon-offset-kg: uint,
        timestamp: uint
    }
)

;; Participant registry - tracks entities in the circular economy
(define-map participants
    { participant: principal }
    {
        name: (string-ascii 128),
        participant-type: (string-ascii 32),
        materials-processed: uint,
        total-carbon-offset: uint,
        reputation-score: uint,
        registered-at: uint
    }
)

;; Material ownership history
(define-map material-ownership-history
    { material-id: uint, sequence: uint }
    {
        previous-owner: principal,
        new-owner: principal,
        transferred-at: uint
    }
)

;; Valorization rewards - tracks incentives for circular practices
(define-map valorization-rewards
    { participant: principal }
    {
        total-rewards: uint,
        materials-valorized: uint,
        carbon-credits: uint
    }
)

;; public functions
;;

;; Register a new participant in the circular economy
(define-public (register-participant (name (string-ascii 128)) (participant-type (string-ascii 32)))
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? participants { participant: caller })) err-already-exists)
        (ok (map-set participants
            { participant: caller }
            {
                name: name,
                participant-type: participant-type,
                materials-processed: u0,
                total-carbon-offset: u0,
                reputation-score: u100,
                registered-at: stacks-block-height
            }
        ))
    )
)

;; Register a new material/waste stream
(define-public (register-material
    (category uint)
    (description (string-ascii 256))
    (weight-kg uint)
    (origin-location (string-ascii 128)))
    (let
        (
            (new-material-id (+ (var-get material-id-nonce) u1))
            (caller tx-sender)
        )
        (asserts! (> weight-kg u0) err-invalid-amount)
        (asserts! (and (>= category category-organic) (<= category category-construction)) err-invalid-category)

        ;; Create material entry
        (map-set materials
            { material-id: new-material-id }
            {
                owner: caller,
                category: category,
                description: description,
                weight-kg: weight-kg,
                status: status-waste,
                origin-location: origin-location,
                created-at: stacks-block-height,
                updated-at: stacks-block-height
            }
        )

        ;; Update nonce
        (var-set material-id-nonce new-material-id)

        ;; Update total waste diverted
        (var-set total-waste-diverted (+ (var-get total-waste-diverted) weight-kg))

        (ok new-material-id)
    )
)

;; Update material status in the circular flow
(define-public (update-material-status (material-id uint) (new-status uint))
    (let
        (
            (material (unwrap! (map-get? materials { material-id: material-id }) err-not-found))
            (caller tx-sender)
        )
        (asserts! (is-eq (get owner material) caller) err-unauthorized)
        (asserts! (and (>= new-status status-waste) (<= new-status status-regenerated)) err-invalid-status)

        (ok (map-set materials
            { material-id: material-id }
            (merge material { status: new-status, updated-at: stacks-block-height })
        ))
    )
)

;; Record a transformation process (waste to value)
(define-public (record-transformation
    (input-material-id uint)
    (output-material-id uint)
    (transformation-type (string-ascii 64))
    (energy-used-kwh uint)
    (carbon-offset-kg uint))
    (let
        (
            (new-transformation-id (+ (var-get transformation-id-nonce) u1))
            (caller tx-sender)
            (input-material (unwrap! (map-get? materials { material-id: input-material-id }) err-not-found))
            (output-material (unwrap! (map-get? materials { material-id: output-material-id }) err-not-found))
            (participant-data (unwrap! (map-get? participants { participant: caller }) err-not-found))
        )
        (asserts! (is-eq (get owner input-material) caller) err-unauthorized)

        ;; Record transformation
        (map-set transformations
            { transformation-id: new-transformation-id }
            {
                input-material-id: input-material-id,
                output-material-id: output-material-id,
                processor: caller,
                transformation-type: transformation-type,
                energy-used-kwh: energy-used-kwh,
                carbon-offset-kg: carbon-offset-kg,
                timestamp: stacks-block-height
            }
        )

        ;; Update input material status to processing
        (map-set materials
            { material-id: input-material-id }
            (merge input-material { status: status-processing, updated-at: stacks-block-height })
        )

        ;; Update output material status to valorized
        (map-set materials
            { material-id: output-material-id }
            (merge output-material { status: status-valorized, updated-at: stacks-block-height })
        )

        ;; Update participant stats
        (map-set participants
            { participant: caller }
            (merge participant-data {
                materials-processed: (+ (get materials-processed participant-data) u1),
                total-carbon-offset: (+ (get total-carbon-offset participant-data) carbon-offset-kg)
            })
        )

        ;; Update transformation nonce
        (var-set transformation-id-nonce new-transformation-id)

        ;; Update total materials valorized
        (var-set total-materials-valorized (+ (var-get total-materials-valorized) u1))

        (ok new-transformation-id)
    )
)

;; Transfer material ownership
(define-public (transfer-material (material-id uint) (new-owner principal))
    (let
        (
            (material (unwrap! (map-get? materials { material-id: material-id }) err-not-found))
            (caller tx-sender)
            (current-owner (get owner material))
        )
        (asserts! (is-eq current-owner caller) err-unauthorized)

        ;; Update material ownership
        (map-set materials
            { material-id: material-id }
            (merge material { owner: new-owner, updated-at: stacks-block-height })
        )

        ;; Record ownership history
        (let
            (
                (history-count (get-material-transfer-count material-id))
            )
            (map-set material-ownership-history
                { material-id: material-id, sequence: history-count }
                {
                    previous-owner: caller,
                    new-owner: new-owner,
                    transferred-at: stacks-block-height
                }
            )
        )

        (ok true)
    )
)

;; Award valorization rewards to participants
(define-public (award-valorization-reward (participant principal) (reward-amount uint) (carbon-credits uint))
    (let
        (
            (caller tx-sender)
            (current-rewards (default-to
                { total-rewards: u0, materials-valorized: u0, carbon-credits: u0 }
                (map-get? valorization-rewards { participant: participant })
            ))
        )
        (asserts! (is-eq caller contract-owner) err-owner-only)

        (ok (map-set valorization-rewards
            { participant: participant }
            {
                total-rewards: (+ (get total-rewards current-rewards) reward-amount),
                materials-valorized: (+ (get materials-valorized current-rewards) u1),
                carbon-credits: (+ (get carbon-credits current-rewards) carbon-credits)
            }
        ))
    )
)

;; read only functions
;;

;; Get material details
(define-read-only (get-material (material-id uint))
    (map-get? materials { material-id: material-id })
)

;; Get transformation details
(define-read-only (get-transformation (transformation-id uint))
    (map-get? transformations { transformation-id: transformation-id })
)

;; Get participant details
(define-read-only (get-participant (participant principal))
    (map-get? participants { participant: participant })
)

;; Get valorization rewards for a participant
(define-read-only (get-rewards (participant principal))
    (map-get? valorization-rewards { participant: participant })
)

;; Get total waste diverted from landfills
(define-read-only (get-total-waste-diverted)
    (ok (var-get total-waste-diverted))
)

;; Get total materials valorized
(define-read-only (get-total-materials-valorized)
    (ok (var-get total-materials-valorized))
)

;; Get current material ID nonce
(define-read-only (get-material-id-nonce)
    (ok (var-get material-id-nonce))
)

;; Get current transformation ID nonce
(define-read-only (get-transformation-id-nonce)
    (ok (var-get transformation-id-nonce))
)

;; Get material ownership history entry
(define-read-only (get-ownership-history (material-id uint) (sequence uint))
    (map-get? material-ownership-history { material-id: material-id, sequence: sequence })
)

;; private functions
;;

;; Get count of material transfers
(define-private (get-material-transfer-count (material-id uint))
    (let
        (
            (check-sequence u0)
        )
        (match (map-get? material-ownership-history { material-id: material-id, sequence: check-sequence })
            entry (+ check-sequence u1)
            u0
        )
    )
)
