;; BloodFi - Blood Donation Token System
;; A decentralized reward system for verified blood donors
;; Implements SIP-010 fungible token standard with donation tracking

;; ===== CONSTANTS =====

;; Token metadata
(define-constant TOKEN_NAME "BloodFi Token")
(define-constant TOKEN_SYMBOL "BFI")
(define-constant TOKEN_DECIMALS u8)
(define-constant INITIAL_SUPPLY u1000000000000) ;; 1M tokens with 8 decimals

;; Error codes
(define-constant ERR_UNAUTHORIZED (err u401))
(define-constant ERR_INSUFFICIENT_BALANCE (err u402))
(define-constant ERR_INVALID_RECIPIENT (err u403))
(define-constant ERR_DONOR_NOT_REGISTERED (err u404))
(define-constant ERR_DONOR_NOT_ELIGIBLE (err u405))
(define-constant ERR_ALREADY_REGISTERED (err u406))
(define-constant ERR_INVALID_VERIFIER (err u407))
(define-constant ERR_CONTRACT_PAUSED (err u408))
(define-constant ERR_INVALID_AMOUNT (err u409))
(define-constant ERR_COOLDOWN_PERIOD (err u410))

;; Reward amounts (in micro-tokens)
(define-constant FIRST_DONATION_REWARD u10000000000) ;; 100 BFI
(define-constant REGULAR_DONATION_REWARD u5000000000) ;; 50 BFI
(define-constant RARE_BLOOD_BONUS u2500000000)       ;; 25 BFI bonus
(define-constant MILESTONE_10_REWARD u25000000000)   ;; 250 BFI
(define-constant MILESTONE_25_REWARD u50000000000)   ;; 500 BFI
(define-constant MILESTONE_50_REWARD u100000000000)  ;; 1000 BFI

;; Time constants (blocks)
(define-constant DONATION_COOLDOWN u144) ;; ~24 hours at 10min/block
(define-constant MIN_DONATION_INTERVAL u8640) ;; ~60 days

;; Contract owner (deployer)
(define-constant CONTRACT_OWNER tx-sender)

;; ===== DATA VARIABLES =====

;; Total token supply tracking
(define-data-var total-supply uint INITIAL_SUPPLY)

;; Contract state management
(define-data-var contract-paused bool false)

;; Donation statistics
(define-data-var total-donations uint u0)
(define-data-var total-donors uint u0)

;; ===== DATA MAPS =====

;; SIP-010 standard token balances
(define-map balances principal uint)

;; Token allowances for transfers
(define-map allowances {owner: principal, spender: principal} uint)

;; Authorized verifiers (medical professionals)
(define-map verifiers principal bool)

;; Donor profiles
(define-map donors principal {
  registered-at: uint,
  total-donations: uint,
  last-donation-block: uint,
  blood-type: (string-ascii 3),
  is-rare-type: bool,
  lifetime-rewards: uint,
  is-eligible: bool
})

;; Individual donation records
(define-map donation-records uint {
  donor: principal,
  verifier: principal,
  block-height: uint,
  blood-type: (string-ascii 3),
  reward-amount: uint,
  is-first-donation: bool
})

;; Track next donation ID
(define-data-var next-donation-id uint u1)

;; Emergency reward pool
(define-data-var emergency-pool uint u0)

;; ===== SIP-010 TOKEN FUNCTIONS =====

;; Get token name
(define-read-only (get-name)
  (ok TOKEN_NAME))

;; Get token symbol
(define-read-only (get-symbol)
  (ok TOKEN_SYMBOL))

;; Get token decimals
(define-read-only (get-decimals)
  (ok TOKEN_DECIMALS))

;; Get total supply
(define-read-only (get-total-supply)
  (ok (var-get total-supply)))

;; Get token URI (not implemented)
(define-read-only (get-token-uri)
  (ok none))

;; Get balance of account
(define-read-only (get-balance (account principal))
  (ok (default-to u0 (map-get? balances account))))

;; Transfer tokens
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
  (begin
    (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    (asserts! (is-eq tx-sender sender) ERR_UNAUTHORIZED)
    (asserts! (not (is-eq sender recipient)) ERR_INVALID_RECIPIENT)
    
    (let (
      (sender-balance (unwrap! (get-balance sender) ERR_INSUFFICIENT_BALANCE))
    )
      (asserts! (>= sender-balance amount) ERR_INSUFFICIENT_BALANCE)
      
      (let (
        (sender-current (default-to u0 (map-get? balances sender)))
        (recipient-current (default-to u0 (map-get? balances recipient)))
      )
        (map-set balances sender (- sender-current amount))
        (map-set balances recipient (+ recipient-current amount))
        (print {action: "transfer", sender: sender, recipient: recipient, amount: amount, memo: memo})
        (ok true)
      )
    )
  )
)


;; ===== ADMIN FUNCTIONS =====

;; Add authorized verifier
(define-public (add-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
    
    (map-set verifiers verifier true)
    (print {action: "verifier-added", verifier: verifier})
    (ok true)
  )
)

;; Remove verifier authorization
(define-public (remove-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (map-delete verifiers verifier)
    (print {action: "verifier-removed", verifier: verifier})
    (ok true)
  )
)

;; Pause contract operations
(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (var-set contract-paused true)
    (print {action: "contract-paused"})
    (ok true)
  )
)

;; Resume contract operations
(define-public (resume-contract)
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    
    (var-set contract-paused false)
    (print {action: "contract-resumed"})
    (ok true)
  )
)

;; Emergency mint to reward pool
(define-public (emergency-mint (amount uint))
  (begin
    (asserts! (is-eq tx-sender CONTRACT_OWNER) ERR_UNAUTHORIZED)
    (asserts! (> amount u0) ERR_INVALID_AMOUNT)
    
    (var-set emergency-pool (+ (var-get emergency-pool) amount))
    (var-set total-supply (+ (var-get total-supply) amount))
    (print {action: "emergency-mint", amount: amount})
    (ok true)
  )
)

;; ===== DONOR FUNCTIONS =====

;; Register as a blood donor
(define-public (register-donor (blood-type (string-ascii 3)))
  (let (
    (existing-donor (map-get? donors tx-sender))
  )
    (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
    (asserts! (is-none existing-donor) ERR_ALREADY_REGISTERED)
    
    (let (
      (is-rare (is-rare-blood-type blood-type))
    )
      (map-set donors tx-sender {
        registered-at: stacks-block-height,
        total-donations: u0,
        last-donation-block: u0,
        blood-type: blood-type,
        is-rare-type: is-rare,
        lifetime-rewards: u0,
        is-eligible: true
      })
      
      (var-set total-donors (+ (var-get total-donors) u1))
      (print {action: "donor-registered", donor: tx-sender, blood-type: blood-type, is-rare: is-rare})
      (ok true)
    )
  )
)

;; Record a blood donation (verifier only)
(define-public (record-donation (donor principal))
  (let (
    (verifier-authorized (default-to false (map-get? verifiers tx-sender)))
    (donor-info (unwrap! (map-get? donors donor) ERR_DONOR_NOT_REGISTERED))
    (donation-id (var-get next-donation-id))
  )
    (asserts! (not (var-get contract-paused)) ERR_CONTRACT_PAUSED)
    (asserts! verifier-authorized ERR_INVALID_VERIFIER)
    (asserts! (get is-eligible donor-info) ERR_DONOR_NOT_ELIGIBLE)
    
    ;; Check cooldown period
    (asserts! (>= (- stacks-block-height (get last-donation-block donor-info)) DONATION_COOLDOWN) ERR_COOLDOWN_PERIOD)
    
    (let (
      (is-first (is-eq (get total-donations donor-info) u0))
      (new-donation-count (+ (get total-donations donor-info) u1))
      (reward-amount (calculate-reward donor-info is-first new-donation-count))
    )
      ;; Update donor profile
      (map-set donors donor (merge donor-info {
        total-donations: new-donation-count,
        last-donation-block: stacks-block-height,
        lifetime-rewards: (+ (get lifetime-rewards donor-info) reward-amount)
      }))
      
      ;; Create donation record
      (map-set donation-records donation-id {
        donor: donor,
        verifier: tx-sender,
        block-height: stacks-block-height,
        blood-type: (get blood-type donor-info),
        reward-amount: reward-amount,
        is-first-donation: is-first
      })
      
      ;; Mint reward tokens to donor
      (unwrap! (mint-tokens donor reward-amount) ERR_INSUFFICIENT_BALANCE)
      
      ;; Update counters
      (var-set next-donation-id (+ donation-id u1))
      (var-set total-donations (+ (var-get total-donations) u1))
      
      (print {
        action: "donation-recorded",
        donation-id: donation-id,
        donor: donor,
        verifier: tx-sender,
        reward: reward-amount,
        is-first: is-first
      })
      
      (ok donation-id)
    )
  )
)

;; ===== READ-ONLY FUNCTIONS =====

;; Check if donor is registered and eligible
(define-read-only (is-eligible-donor (donor principal))
  (match (map-get? donors donor)
    donor-info (and 
                 (get is-eligible donor-info)
                 (>= (- stacks-block-height (get last-donation-block donor-info)) DONATION_COOLDOWN))
    false
  )
)

;; Get donor information
(define-read-only (get-donor-info (donor principal))
  (map-get? donors donor)
)

;; Get donation record
(define-read-only (get-donation-record (donation-id uint))
  (map-get? donation-records donation-id)
)

;; Get contract statistics
(define-read-only (get-contract-stats)
  {
    total-donations: (var-get total-donations),
    total-donors: (var-get total-donors),
    total-supply: (var-get total-supply),
    contract-paused: (var-get contract-paused)
  }
)

;; Check if principal is authorized verifier
(define-read-only (is-verifier (principal principal))
  (default-to false (map-get? verifiers principal))
)

;; ===== PRIVATE HELPER FUNCTIONS =====

;; Determine if blood type is rare
(define-private (is-rare-blood-type (blood-type (string-ascii 3)))
  (or 
    (is-eq blood-type "AB+")
    (is-eq blood-type "AB-")
    (is-eq blood-type "B-")
    (is-eq blood-type "A-")
    (is-eq blood-type "O-")
  )
)

;; Calculate reward amount based on donation history
(define-private (calculate-reward (donor-info {registered-at: uint, total-donations: uint, last-donation-block: uint, blood-type: (string-ascii 3), is-rare-type: bool, lifetime-rewards: uint, is-eligible: bool}) (is-first bool) (donation-count uint))
  (let (
    (base-reward (if is-first FIRST_DONATION_REWARD REGULAR_DONATION_REWARD))
    (rare-bonus (if (get is-rare-type donor-info) RARE_BLOOD_BONUS u0))
    (milestone-bonus (get-milestone-bonus donation-count))
  )
    (+ base-reward rare-bonus milestone-bonus)
  )
)

;; Get milestone bonus for donation count
(define-private (get-milestone-bonus (count uint))
  (if (is-eq count u50)
    MILESTONE_50_REWARD
    (if (is-eq count u25)
      MILESTONE_25_REWARD
      (if (is-eq count u10)
        MILESTONE_10_REWARD
        u0
      )
    )
  )
)

;; Internal token minting function
(define-private (mint-tokens (recipient principal) (amount uint))
  (let (
    (current-balance (default-to u0 (map-get? balances recipient)))
  )
    (map-set balances recipient (+ current-balance amount))
    (ok true)
  )
)

;; ===== INITIALIZATION =====

;; Initialize contract by giving deployer initial supply
(map-set balances CONTRACT_OWNER INITIAL_SUPPLY)
(map-set verifiers CONTRACT_OWNER true)

