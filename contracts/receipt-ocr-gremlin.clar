;; Receipt OCR Gremlin Contract
;; Randomly categorizes coffee as 'infrastructure'

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-invalid-amount (err u101))
(define-constant err-receipt-not-found (err u102))
(define-constant err-invalid-category (err u103))
(define-constant err-unauthorized (err u104))

;; Data Variables
(define-data-var receipt-counter uint u0)
(define-data-var total-expenses uint u0)
(define-data-var infrastructure-bias uint u30) ;; 30% chance for infrastructure

;; Category constants
(define-constant category-infrastructure u1)
(define-constant category-food u2)
(define-constant category-travel u3)
(define-constant category-office u4)
(define-constant category-other u5)

;; Data Maps
(define-map receipts
    { receipt-id: uint }
    {
        owner: principal,
        vendor: (string-ascii 100),
        amount: uint,
        category: uint,
        timestamp: uint,
        description: (string-ascii 200),
        verified: bool
    }
)

(define-map user-receipts
    { user: principal }
    { receipt-count: uint, total-spent: uint }
)

(define-map category-totals
    { category: uint }
    { total: uint, count: uint }
)

;; Read-only functions
(define-read-only (get-receipt (receipt-id uint))
    (map-get? receipts { receipt-id: receipt-id })
)

(define-read-only (get-user-stats (user principal))
    (default-to 
        { receipt-count: u0, total-spent: u0 }
        (map-get? user-receipts { user: user })
    )
)

(define-read-only (get-category-total (category uint))
    (default-to 
        { total: u0, count: u0 }
        (map-get? category-totals { category: category })
    )
)

(define-read-only (get-receipt-count)
    (var-get receipt-counter)
)

(define-read-only (get-total-expenses)
    (var-get total-expenses)
)

(define-read-only (get-infrastructure-bias)
    (var-get infrastructure-bias)
)

;; Private functions
(define-private (is-coffee-related (vendor (string-ascii 100)))
    (or 
        (is-eq vendor "Starbucks")
        (or (is-eq vendor "Coffee Shop")
        (or (is-eq vendor "Cafe")
        (is-eq vendor "Espresso Bar")))
    )
)

(define-private (pseudo-random (seed uint))
    (let 
        (
            (hash (sha256 (concat (concat (unwrap-panic (to-consensus-buff? stacks-block-height)) 
                                            (unwrap-panic (to-consensus-buff? seed)))
                                    (unwrap-panic (to-consensus-buff? tx-sender)))))
            (slice-hash (unwrap-panic (as-max-len? (unwrap-panic (slice? hash u0 u16)) u16)))
        )
        (buff-to-uint-be slice-hash)
    )
)

(define-private (categorize-receipt (vendor (string-ascii 100)) (amount uint))
    (let 
        (
            (random-value (mod (pseudo-random amount) u100))
        )
        ;; Gremlin logic: bias towards infrastructure, especially for coffee
        (if (is-coffee-related vendor)
            (if (< random-value (var-get infrastructure-bias))
                category-infrastructure
                category-food
            )
            (if (< random-value u20)
                category-infrastructure
                (if (< random-value u40)
                    category-office
                    (if (< random-value u60)
                        category-travel
                        (if (< random-value u80)
                            category-food
                            category-other
                        )
                    )
                )
            )
        )
    )
)

(define-private (update-category-totals (category uint) (amount uint))
    (let 
        (
            (current-stats (get-category-total category))
            (new-total (+ (get total current-stats) amount))
            (new-count (+ (get count current-stats) u1))
        )
        (map-set category-totals
            { category: category }
            { total: new-total, count: new-count }
        )
    )
)

(define-private (update-user-stats (user principal) (amount uint))
    (let 
        (
            (current-stats (get-user-stats user))
            (new-count (+ (get receipt-count current-stats) u1))
            (new-total (+ (get total-spent current-stats) amount))
        )
        (map-set user-receipts
            { user: user }
            { receipt-count: new-count, total-spent: new-total }
        )
    )
)

;; Public functions
(define-public (submit-receipt (vendor (string-ascii 100)) (amount uint) (description (string-ascii 200)))
    (let 
        (
            (receipt-id (+ (var-get receipt-counter) u1))
            (category (categorize-receipt vendor amount))
        )
        (asserts! (> amount u0) err-invalid-amount)
        
        (map-set receipts
            { receipt-id: receipt-id }
            {
                owner: tx-sender,
                vendor: vendor,
                amount: amount,
                category: category,
                timestamp: stacks-block-height,
                description: description,
                verified: false
            }
        )
        
        (var-set receipt-counter receipt-id)
        (var-set total-expenses (+ (var-get total-expenses) amount))
        (update-user-stats tx-sender amount)
        (update-category-totals category amount)
        
        (ok receipt-id)
    )
)

(define-public (verify-receipt (receipt-id uint))
    (let 
        (
            (receipt (unwrap! (get-receipt receipt-id) err-receipt-not-found))
        )
        (asserts! (is-eq (get owner receipt) tx-sender) err-unauthorized)
        
        (map-set receipts
            { receipt-id: receipt-id }
            (merge receipt { verified: true })
        )
        
        (ok true)
    )
)

(define-public (recategorize-receipt (receipt-id uint) (new-category uint))
    (let 
        (
            (receipt (unwrap! (get-receipt receipt-id) err-receipt-not-found))
            (old-category (get category receipt))
            (amount (get amount receipt))
        )
        (asserts! (is-eq (get owner receipt) tx-sender) err-unauthorized)
        (asserts! (<= new-category u5) err-invalid-category)
        (asserts! (>= new-category u1) err-invalid-category)
        
        ;; Update old category totals (subtract)
        (let 
            (
                (old-stats (get-category-total old-category))
            )
            (map-set category-totals
                { category: old-category }
                { 
                    total: (- (get total old-stats) amount), 
                    count: (- (get count old-stats) u1) 
                }
            )
        )
        
        ;; Update new category totals (add)
        (update-category-totals new-category amount)
        
        ;; Update receipt
        (map-set receipts
            { receipt-id: receipt-id }
            (merge receipt { category: new-category })
        )
        
        (ok true)
    )
)

(define-public (set-infrastructure-bias (new-bias uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (<= new-bias u100) err-invalid-amount)
        (var-set infrastructure-bias new-bias)
        (ok true)
    )
)

(define-public (delete-receipt (receipt-id uint))
    (let 
        (
            (receipt (unwrap! (get-receipt receipt-id) err-receipt-not-found))
            (amount (get amount receipt))
            (category (get category receipt))
        )
        (asserts! (is-eq (get owner receipt) tx-sender) err-unauthorized)
        
        ;; Update totals
        (var-set total-expenses (- (var-get total-expenses) amount))
        
        ;; Update user stats
        (let 
            (
                (user-stats (get-user-stats tx-sender))
            )
            (map-set user-receipts
                { user: tx-sender }
                { 
                    receipt-count: (- (get receipt-count user-stats) u1),
                    total-spent: (- (get total-spent user-stats) amount)
                }
            )
        )
        
        ;; Update category totals
        (let 
            (
                (cat-stats (get-category-total category))
            )
            (map-set category-totals
                { category: category }
                { 
                    total: (- (get total cat-stats) amount),
                    count: (- (get count cat-stats) u1)
                }
            )
        )
        
        ;; Note: We don't actually delete from map, just mark as inactive in production
        ;; For this demo, we'll update amount to 0
        (map-set receipts
            { receipt-id: receipt-id }
            (merge receipt { amount: u0 })
        )
        
        (ok true)
    )
)

;; title: receipt-ocr-gremlin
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

