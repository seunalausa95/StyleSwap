;; CurlCred Smart Contract
;; Micro-lending platform for stylists

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u1))
(define-constant err-loan-not-found (err u2))
(define-constant err-invalid-amount (err u3))
(define-constant err-not-established (err u4))
(define-constant err-loan-already-accepted (err u5))
(define-constant err-invalid-status (err u6))
(define-constant err-invalid-principal (err u7))
(define-constant err-invalid-terms (err u8))

;; Data Maps
(define-map established-stylists principal bool)

(define-map loan-offers
  { loan-id: uint }
  {
    lender: principal,
    borrower: principal,
    amount: uint,
    interest-rate: uint,
    term-months: uint,
    status: (string-ascii 20),
    created-at: uint,
    accepted-at: (optional uint)
  }
)

(define-map loan-repayments
  { loan-id: uint }
  {
    total-repaid: uint,
    last-payment-at: uint
  }
)

;; Data Variables
(define-data-var next-loan-id uint u0)

;; Add established stylist with validation
(define-public (add-established-stylist (stylist principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (asserts! (not (is-eq stylist (as-contract tx-sender))) err-invalid-principal)
    (ok (map-set established-stylists stylist true))
  )
)

;; Remove established stylist with validation
(define-public (remove-established-stylist (stylist principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-unauthorized)
    (asserts! (not (is-eq stylist (as-contract tx-sender))) err-invalid-principal)
    (ok (map-set established-stylists stylist false))
  )
)

;; Create loan offer with full parameter validation
(define-public (create-loan-offer (borrower principal) (amount uint) (interest-rate uint) (term-months uint))
  (begin
    (asserts! (is-eq (default-to false (map-get? established-stylists tx-sender)) true) err-not-established)
    (asserts! (not (is-eq borrower (as-contract tx-sender))) err-invalid-principal)
    (asserts! (> amount u0) err-invalid-amount)
    (asserts! (> interest-rate u0) err-invalid-terms)
    (asserts! (> term-months u0) err-invalid-terms)
    (let ((loan-id (var-get next-loan-id)))
      (map-set loan-offers
        { loan-id: loan-id }
        {
          lender: tx-sender,
          borrower: borrower,
          amount: amount,
          interest-rate: interest-rate,
          term-months: term-months,
          status: "pending",
          created-at: block-height,
          accepted-at: none
        }
      )
      (var-set next-loan-id (+ loan-id u1))
      (ok loan-id)
    )
  )
)

;; Accept loan offer with validation
(define-public (accept-loan-offer (loan-id uint))
  (let ((loan (unwrap! (map-get? loan-offers { loan-id: loan-id }) err-loan-not-found)))
    (begin
      (asserts! (is-eq tx-sender (get borrower loan)) err-unauthorized)
      (asserts! (is-eq (get status loan) "pending") err-loan-already-accepted)
      (map-set loan-offers
        { loan-id: loan-id }
        (merge loan { status: "accepted", accepted-at: (some block-height) })
      )
      (ok true)
    )
  )
)

;; Reject loan offer with validation
(define-public (reject-loan-offer (loan-id uint))
  (let ((loan (unwrap! (map-get? loan-offers { loan-id: loan-id }) err-loan-not-found)))
    (begin
      (asserts! (is-eq tx-sender (get borrower loan)) err-unauthorized)
      (asserts! (is-eq (get status loan) "pending") err-loan-already-accepted)
      (map-set loan-offers
        { loan-id: loan-id }
        (merge loan { status: "rejected" })
      )
      (ok true)
    )
  )
)

;; Repay loan with full validation
(define-public (repay-loan (loan-id uint) (amount uint))
  (let ((loan (unwrap! (map-get? loan-offers { loan-id: loan-id }) err-loan-not-found))
        (repayment (default-to { total-repaid: u0, last-payment-at: u0 } (map-get? loan-repayments { loan-id: loan-id }))))
    (begin
      (asserts! (is-eq tx-sender (get borrower loan)) err-unauthorized)
      (asserts! (is-eq (get status loan) "accepted") err-invalid-status)
      (asserts! (> amount u0) err-invalid-amount)
      (asserts! (<= (+ (get total-repaid repayment) amount) (+ (get amount loan) (/ (* (get amount loan) (get interest-rate loan)) u100))) err-invalid-amount)
      (map-set loan-repayments
        { loan-id: loan-id }
        {
          total-repaid: (+ (get total-repaid repayment) amount),
          last-payment-at: block-height
        }
      )
      (ok true)
    )
  )
)

;; Complete loan with validation
(define-public (complete-loan (loan-id uint))
  (let ((loan (unwrap! (map-get? loan-offers { loan-id: loan-id }) err-loan-not-found))
        (repayment (unwrap! (map-get? loan-repayments { loan-id: loan-id }) err-loan-not-found)))
    (begin
      (asserts! (is-eq tx-sender (get lender loan)) err-unauthorized)
      (asserts! (is-eq (get status loan) "accepted") err-invalid-status)
      (asserts! (>= (get total-repaid repayment) (get amount loan)) err-invalid-amount)
      (map-set loan-offers
        { loan-id: loan-id }
        (merge loan { status: "completed" })
      )
      (ok true)
    )
  )
)

;; Read-only function: Get loan details
(define-read-only (get-loan (loan-id uint))
  (map-get? loan-offers { loan-id: loan-id })
)

;; Read-only function: Get repayment details
(define-read-only (get-repayment (loan-id uint))
  (map-get? loan-repayments { loan-id: loan-id })
)

;; Read-only function: Check if stylist is established
(define-read-only (is-established-stylist (stylist principal))
  (default-to false (map-get? established-stylists stylist))
)

;; Read-only function: Get next loan ID
(define-read-only (get-next-loan-id)
  (var-get next-loan-id)
)
