;; CircLoop - Circular Economy Token Tracking System
;; Tracks waste valorization, recycling innovation, and resource recovery systems

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-status (err u105))

;; Data Variables
(define-data-var material-id-nonce uint u0)
(define-data-var valorization-id-nonce uint u0)
(define-data-var innovation-id-nonce uint u0)
(define-data-var recovery-id-nonce uint u0)

;; Token reward rates (in micro-tokens)
(define-data-var valorization-reward uint u100)
(define-data-var innovation-reward uint u500)
(define-data-var recovery-reward uint u200)

;; Data Maps

;; Waste Material Registry
(define-map waste-materials
    { material-id: uint }
    {
        material-type: (string-ascii 50),
        quantity: uint,
        unit: (string-ascii 20),
        source: principal,
        location: (string-ascii 100),
        registered-at: uint,
        status: (string-ascii 20) ;; "available", "processing", "valorized"
    }
)

;; Valorization Records (waste transformation)
(define-map valorization-records
    { valorization-id: uint }
    {
        material-id: uint,
        processor: principal,
        input-quantity: uint,
        output-quantity: uint,
        output-type: (string-ascii 50),
        efficiency-rate: uint, ;; percentage (0-100)
        timestamp: uint,
        verified: bool
    }
)

;; Recycling Innovation Tracking
(define-map innovation-records
    { innovation-id: uint }
    {
        innovator: principal,
        innovation-name: (string-ascii 100),
        description: (string-ascii 500),
        material-types: (string-ascii 200),
        impact-score: uint, ;; 0-100 scale
        submitted-at: uint,
        approved: bool
    }
)

;; Resource Recovery Events
(define-map recovery-events
    { recovery-id: uint }
    {
        material-id: uint,
        recoverer: principal,
        recovered-quantity: uint,
        recovery-method: (string-ascii 100),
        destination: (string-ascii 100),
        timestamp: uint,
        environmental-impact: uint ;; CO2 saved in kg
    }
)

;; User Statistics
(define-map user-stats
    { user: principal }
    {
        materials-registered: uint,
        valorizations-completed: uint,
        innovations-submitted: uint,
        recoveries-performed: uint,
        total-rewards: uint
    }
)

;; Token Balances for rewards
(define-map token-balances
    { owner: principal }
    { balance: uint }
)

;; Private Functions

(define-private (get-next-material-id)
    (let ((current-id (var-get material-id-nonce)))
        (var-set material-id-nonce (+ current-id u1))
        current-id
    )
)

(define-private (get-next-valorization-id)
    (let ((current-id (var-get valorization-id-nonce)))
        (var-set valorization-id-nonce (+ current-id u1))
        current-id
    )
)

(define-private (get-next-innovation-id)
    (let ((current-id (var-get innovation-id-nonce)))
        (var-set innovation-id-nonce (+ current-id u1))
        current-id
    )
)

(define-private (get-next-recovery-id)
    (let ((current-id (var-get recovery-id-nonce)))
        (var-set recovery-id-nonce (+ current-id u1))
        current-id
    )
)

(define-private (mint-rewards (recipient principal) (amount uint))
    (let (
        (current-balance (default-to u0 (get balance (map-get? token-balances { owner: recipient }))))
    )
        (map-set token-balances
            { owner: recipient }
            { balance: (+ current-balance amount) }
        )
        amount
    )
)

(define-private (update-user-stats-material (user principal))
    (let (
        (stats (default-to
            { materials-registered: u0, valorizations-completed: u0,
              innovations-submitted: u0, recoveries-performed: u0, total-rewards: u0 }
            (map-get? user-stats { user: user })
        ))
    )
        (map-set user-stats
            { user: user }
            (merge stats { materials-registered: (+ (get materials-registered stats) u1) })
        )
    )
)

(define-private (update-user-stats-valorization (user principal) (reward uint))
    (let (
        (stats (default-to
            { materials-registered: u0, valorizations-completed: u0,
              innovations-submitted: u0, recoveries-performed: u0, total-rewards: u0 }
            (map-get? user-stats { user: user })
        ))
    )
        (map-set user-stats
            { user: user }
            (merge stats {
                valorizations-completed: (+ (get valorizations-completed stats) u1),
                total-rewards: (+ (get total-rewards stats) reward)
            })
        )
    )
)

(define-private (update-user-stats-innovation (user principal) (reward uint))
    (let (
        (stats (default-to
            { materials-registered: u0, valorizations-completed: u0,
              innovations-submitted: u0, recoveries-performed: u0, total-rewards: u0 }
            (map-get? user-stats { user: user })
        ))
    )
        (map-set user-stats
            { user: user }
            (merge stats {
                innovations-submitted: (+ (get innovations-submitted stats) u1),
                total-rewards: (+ (get total-rewards stats) reward)
            })
        )
    )
)

(define-private (update-user-stats-recovery (user principal) (reward uint))
    (let (
        (stats (default-to
            { materials-registered: u0, valorizations-completed: u0,
              innovations-submitted: u0, recoveries-performed: u0, total-rewards: u0 }
            (map-get? user-stats { user: user })
        ))
    )
        (map-set user-stats
            { user: user }
            (merge stats {
                recoveries-performed: (+ (get recoveries-performed stats) u1),
                total-rewards: (+ (get total-rewards stats) reward)
            })
        )
    )
)

;; Public Functions

;; Register a new waste material
(define-public (register-material (material-type (string-ascii 50)) (quantity uint) (unit (string-ascii 20)) (location (string-ascii 100)))
    (let (
        (material-id (get-next-material-id))
    )
        (asserts! (> quantity u0) err-invalid-amount)
        (map-set waste-materials
            { material-id: material-id }
            {
                material-type: material-type,
                quantity: quantity,
                unit: unit,
                source: tx-sender,
                location: location,
                registered-at: block-height,
                status: "available"
            }
        )
        (update-user-stats-material tx-sender)
        (ok material-id)
    )
)

;; Record a valorization (waste transformation) event
(define-public (record-valorization
    (material-id uint)
    (input-quantity uint)
    (output-quantity uint)
    (output-type (string-ascii 50))
    (efficiency-rate uint))
    (let (
        (valorization-id (get-next-valorization-id))
        (material (unwrap! (map-get? waste-materials { material-id: material-id }) err-not-found))
        (reward (var-get valorization-reward))
    )
        (asserts! (> input-quantity u0) err-invalid-amount)
        (asserts! (> output-quantity u0) err-invalid-amount)
        (asserts! (<= efficiency-rate u100) err-invalid-amount)

        ;; Update material status
        (map-set waste-materials
            { material-id: material-id }
            (merge material { status: "valorized" })
        )

        ;; Record valorization
        (map-set valorization-records
            { valorization-id: valorization-id }
            {
                material-id: material-id,
                processor: tx-sender,
                input-quantity: input-quantity,
                output-quantity: output-quantity,
                output-type: output-type,
                efficiency-rate: efficiency-rate,
                timestamp: block-height,
                verified: false
            }
        )

        ;; Mint rewards and update stats
        (mint-rewards tx-sender reward)
        (update-user-stats-valorization tx-sender reward)

        (ok valorization-id)
    )
)

;; Submit a recycling innovation
(define-public (submit-innovation
    (innovation-name (string-ascii 100))
    (description (string-ascii 500))
    (material-types (string-ascii 200))
    (impact-score uint))
    (let (
        (innovation-id (get-next-innovation-id))
        (reward (var-get innovation-reward))
    )
        (asserts! (<= impact-score u100) err-invalid-amount)

        (map-set innovation-records
            { innovation-id: innovation-id }
            {
                innovator: tx-sender,
                innovation-name: innovation-name,
                description: description,
                material-types: material-types,
                impact-score: impact-score,
                submitted-at: block-height,
                approved: false
            }
        )

        ;; Mint rewards and update stats
        (mint-rewards tx-sender reward)
        (update-user-stats-innovation tx-sender reward)

        (ok innovation-id)
    )
)

;; Record a resource recovery event
(define-public (record-recovery
    (material-id uint)
    (recovered-quantity uint)
    (recovery-method (string-ascii 100))
    (destination (string-ascii 100))
    (environmental-impact uint))
    (let (
        (recovery-id (get-next-recovery-id))
        (material (unwrap! (map-get? waste-materials { material-id: material-id }) err-not-found))
        (reward (var-get recovery-reward))
    )
        (asserts! (> recovered-quantity u0) err-invalid-amount)

        (map-set recovery-events
            { recovery-id: recovery-id }
            {
                material-id: material-id,
                recoverer: tx-sender,
                recovered-quantity: recovered-quantity,
                recovery-method: recovery-method,
                destination: destination,
                timestamp: block-height,
                environmental-impact: environmental-impact
            }
        )

        ;; Mint rewards and update stats
        (mint-rewards tx-sender reward)
        (update-user-stats-recovery tx-sender reward)

        (ok recovery-id)
    )
)

;; Verify a valorization record (owner only)
(define-public (verify-valorization (valorization-id uint))
    (let (
        (record (unwrap! (map-get? valorization-records { valorization-id: valorization-id }) err-not-found))
    )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set valorization-records
            { valorization-id: valorization-id }
            (merge record { verified: true })
        )

        (ok true)
    )
)

;; Approve an innovation (owner only)
(define-public (approve-innovation (innovation-id uint))
    (let (
        (record (unwrap! (map-get? innovation-records { innovation-id: innovation-id }) err-not-found))
    )
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)

        (map-set innovation-records
            { innovation-id: innovation-id }
            (merge record { approved: true })
        )

        (ok true)
    )
)

;; Update material status (material owner only)
(define-public (update-material-status (material-id uint) (new-status (string-ascii 20)))
    (let (
        (material (unwrap! (map-get? waste-materials { material-id: material-id }) err-not-found))
    )
        (asserts! (is-eq tx-sender (get source material)) err-unauthorized)

        (map-set waste-materials
            { material-id: material-id }
            (merge material { status: new-status })
        )

        (ok true)
    )
)

;; Update reward rates (owner only)
(define-public (set-valorization-reward (new-reward uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set valorization-reward new-reward)
        (ok true)
    )
)

(define-public (set-innovation-reward (new-reward uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set innovation-reward new-reward)
        (ok true)
    )
)

(define-public (set-recovery-reward (new-reward uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set recovery-reward new-reward)
        (ok true)
    )
)

;; Read-only Functions

(define-read-only (get-material (material-id uint))
    (map-get? waste-materials { material-id: material-id })
)

(define-read-only (get-valorization (valorization-id uint))
    (map-get? valorization-records { valorization-id: valorization-id })
)

(define-read-only (get-innovation (innovation-id uint))
    (map-get? innovation-records { innovation-id: innovation-id })
)

(define-read-only (get-recovery (recovery-id uint))
    (map-get? recovery-events { recovery-id: recovery-id })
)

(define-read-only (get-user-stats (user principal))
    (map-get? user-stats { user: user })
)

(define-read-only (get-token-balance (owner principal))
    (default-to u0 (get balance (map-get? token-balances { owner: owner })))
)

(define-read-only (get-material-count)
    (var-get material-id-nonce)
)

(define-read-only (get-valorization-count)
    (var-get valorization-id-nonce)
)

(define-read-only (get-innovation-count)
    (var-get innovation-id-nonce)
)

(define-read-only (get-recovery-count)
    (var-get recovery-id-nonce)
)

(define-read-only (get-contract-owner)
    contract-owner
)

(define-read-only (get-reward-rates)
    {
        valorization: (var-get valorization-reward),
        innovation: (var-get innovation-reward),
        recovery: (var-get recovery-reward)
    }
)
