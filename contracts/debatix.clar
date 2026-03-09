;; Debatix - Tokenized Debate Clubs Smart Contract
;; A decentralized platform for intellectual discourse with token rewards

;; ========================================
;; CONSTANTS
;; ========================================

(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-registered (err u101))
(define-constant err-insufficient-funds (err u102))
(define-constant err-debate-not-found (err u103))
(define-constant err-already-voted (err u104))
(define-constant err-debate-expired (err u105))
(define-constant err-unauthorized (err u106))
(define-constant err-argument-not-found (err u107))
(define-constant err-invalid-vote (err u108))
(define-constant err-already-registered (err u109))
(define-constant err-debate-not-active (err u110))
(define-constant err-already-claimed (err u111))
(define-constant err-reward-limit-reached (err u112))

;; Reward amounts in microSTX equivalent
(define-constant debate-creation-reward u50000000)  ;; 50 DEBATE tokens
(define-constant argument-submission-reward u25000000)  ;; 25 DEBATE tokens
(define-constant upvote-reward u10000000)  ;; 10 DEBATE tokens per upvote
(define-constant voting-participation-reward u5000000)  ;; 5 DEBATE tokens per vote cast
(define-constant minimum-stake-amount u100000000)  ;; 100 DEBATE tokens to create debate

;; ========================================
;; DATA VARIABLES
;; ========================================

(define-data-var next-debate-id uint u1)
(define-data-var next-argument-id uint u1)
(define-data-var total-supply uint u0)
(define-data-var contract-initialized bool false)

;; ========================================
;; DATA MAPS
;; ========================================

;; User registration and profile data
(define-map users
  principal
  {
    registered: bool,
    reputation-score: uint,
    debates-created: uint,
    arguments-submitted: uint,
    votes-cast: uint,
    tokens-earned: uint
  }
)

;; User token balances
(define-map token-balances principal uint)

;; Debate information
(define-map debates
  uint
  {
    creator: principal,
    title: (string-ascii 100),
    description: (string-ascii 500),
    category: (string-ascii 50),
    status: (string-ascii 20),
    total-arguments: uint,
    total-votes: uint,
    reward-pool: uint,
    stake-amount: uint,
    resolved: bool
  }
)

;; Arguments within debates
(define-map arguments
  uint
  {
    debate-id: uint,
    author: principal,
    content: (string-ascii 1000),
    position: (string-ascii 20),
    upvotes: uint,
    downvotes: uint,
    reward-claimed: bool,
    flagged: bool
  }
)

;; Vote tracking to prevent double voting
(define-map votes
  { voter: principal, argument-id: uint }
  {
    vote-type: (string-ascii 10)
  }
)

;; Staking information
(define-map stakes
  { user: principal, debate-id: uint }
  uint
)

;; ========================================
;; PRIVATE FUNCTIONS
;; ========================================

;; Mint tokens to user
(define-private (mint-tokens (recipient principal) (amount uint))
  (begin
    (map-set token-balances recipient (+ (get-token-balance recipient) amount))
    (var-set total-supply (+ (var-get total-supply) amount))
    (ok amount)
  )
)

;; Transfer tokens between users
(define-private (transfer-tokens (sender principal) (recipient principal) (amount uint))
  (let
    (
      (sender-balance (get-token-balance sender))
    )
    (if (>= sender-balance amount)
      (begin
        (map-set token-balances sender (- sender-balance amount))
        (map-set token-balances recipient (+ (get-token-balance recipient) amount))
        (ok amount)
      )
      err-insufficient-funds
    )
  )
)

;; Check if debate is active
(define-private (is-debate-active (debate-id uint))
  (match (map-get? debates debate-id)
    debate-data
    (is-eq (get status debate-data) "active")
    false
  )
)

;; Update user statistics
(define-private (update-user-stats (user principal) (stat-type (string-ascii 20)))
  (match (map-get? users user)
    user-data
    (let
      (
        (updated-data
          (if (is-eq stat-type "debate")
            (merge user-data { debates-created: (+ (get debates-created user-data) u1) })
            (if (is-eq stat-type "argument")
              (merge user-data { arguments-submitted: (+ (get arguments-submitted user-data) u1) })
              (if (is-eq stat-type "vote")
                (merge user-data { votes-cast: (+ (get votes-cast user-data) u1) })
                user-data
              )
            )
          )
        )
      )
      (map-set users user updated-data)
      (ok true)
    )
    err-not-registered
  )
)

;; ========================================
;; READ-ONLY FUNCTIONS
;; ========================================

;; Get token balance for a user
(define-read-only (get-token-balance (user principal))
  (default-to u0 (map-get? token-balances user))
)

;; Get total token supply
(define-read-only (get-total-supply)
  (var-get total-supply)
)

;; Get user profile information
(define-read-only (get-user-info (user principal))
  (map-get? users user)
)

;; Get debate information
(define-read-only (get-debate-info (debate-id uint))
  (map-get? debates debate-id)
)

;; Get argument information
(define-read-only (get-argument-info (argument-id uint))
  (map-get? arguments argument-id)
)

;; Check if user has voted on an argument
(define-read-only (has-user-voted (user principal) (argument-id uint))
  (is-some (map-get? votes { voter: user, argument-id: argument-id }))
)

;; Check if debate is still active
(define-read-only (get-debate-status (debate-id uint))
  (match (map-get? debates debate-id)
    debate-data
    (ok {
      status: (get status debate-data),
      active: (is-debate-active debate-id)
    })
    err-debate-not-found
  )
)

;; ========================================
;; PUBLIC FUNCTIONS
;; ========================================

;; Initialize contract (only owner)
(define-public (initialize-contract)
  (if (and (is-eq tx-sender contract-owner) (not (var-get contract-initialized)))
    (begin
      (var-set contract-initialized true)
      (unwrap-panic (mint-tokens contract-owner u1000000000))  ;; Mint initial supply to contract owner
      (ok true)
    )
    err-owner-only
  )
)

;; Register a new user
(define-public (register-user (username (string-ascii 50)))
  (if (is-some (map-get? users tx-sender))
    err-already-registered
    (begin
      (map-set users tx-sender {
        registered: true,
        reputation-score: u0,
        debates-created: u0,
        arguments-submitted: u0,
        votes-cast: u0,
        tokens-earned: u0
      })
      (unwrap-panic (mint-tokens tx-sender u50000000))  ;; Welcome bonus: 50 DEBATE tokens
      (ok true)
    )
  )
)

;; Create a new debate
(define-public (create-debate (title (string-ascii 100)) (description (string-ascii 500)) (category (string-ascii 50)))
  (let
    (
      (debate-id (var-get next-debate-id))
      (user-balance (get-token-balance tx-sender))
    )
    (asserts! (is-some (map-get? users tx-sender)) err-not-registered)
    (asserts! (>= user-balance minimum-stake-amount) err-insufficient-funds)
    
    ;; Transfer stake amount to contract
    (unwrap! (transfer-tokens tx-sender contract-owner minimum-stake-amount) err-insufficient-funds)
    
    ;; Create the debate
    (map-set debates debate-id {
      creator: tx-sender,
      title: title,
      description: description,
      category: category,
      status: "active",
      total-arguments: u0,
      total-votes: u0,
      reward-pool: debate-creation-reward,
      stake-amount: minimum-stake-amount,
      resolved: false
    })
    
    ;; Record stake
    (map-set stakes { user: tx-sender, debate-id: debate-id } minimum-stake-amount)
    
    ;; Update counters and user stats
    (var-set next-debate-id (+ debate-id u1))
    (unwrap! (update-user-stats tx-sender "debate") err-not-registered)
    
    ;; Reward creator
    (unwrap-panic (mint-tokens tx-sender debate-creation-reward))
    
    (ok debate-id)
  )
)

;; Submit an argument to a debate
(define-public (submit-argument (debate-id uint) (content (string-ascii 1000)) (position (string-ascii 20)))
  (let
    (
      (argument-id (var-get next-argument-id))
    )
    (asserts! (is-some (map-get? users tx-sender)) err-not-registered)
    (asserts! (is-some (map-get? debates debate-id)) err-debate-not-found)
    (asserts! (is-debate-active debate-id) err-debate-not-active)
    
    ;; Create the argument
    (map-set arguments argument-id {
      debate-id: debate-id,
      author: tx-sender,
      content: content,
      position: position,
      upvotes: u0,
      downvotes: u0,
      reward-claimed: false,
      flagged: false
    })
    
    ;; Update debate argument count
    (match (map-get? debates debate-id)
      debate-data
      (map-set debates debate-id
        (merge debate-data { total-arguments: (+ (get total-arguments debate-data) u1) })
      )
      false
    )
    
    ;; Update counters and user stats
    (var-set next-argument-id (+ argument-id u1))
    (unwrap! (update-user-stats tx-sender "argument") err-not-registered)
    
    ;; Reward for submission
    (unwrap-panic (mint-tokens tx-sender argument-submission-reward))
    
    (ok argument-id)
  )
)

;; Vote on an argument
(define-public (vote-on-argument (argument-id uint) (vote-type (string-ascii 10)))
  (let
    (
      (vote-key { voter: tx-sender, argument-id: argument-id })
    )
    (asserts! (is-some (map-get? users tx-sender)) err-not-registered)
    (asserts! (is-some (map-get? arguments argument-id)) err-argument-not-found)
    (asserts! (is-none (map-get? votes vote-key)) err-already-voted)
    (asserts! (or (is-eq vote-type "upvote") (is-eq vote-type "downvote")) err-invalid-vote)
    
    ;; Record the vote
    (map-set votes vote-key {
      vote-type: vote-type
    })
    
    ;; Update argument vote count
    (match (map-get? arguments argument-id)
      argument-data
      (let
        (
          (updated-argument
            (if (is-eq vote-type "upvote")
              (merge argument-data { upvotes: (+ (get upvotes argument-data) u1) })
              (merge argument-data { downvotes: (+ (get downvotes argument-data) u1) })
            )
          )
        )
        (map-set arguments argument-id updated-argument)
        
        ;; Update debate vote count
        (match (map-get? debates (get debate-id argument-data))
          debate-data
          (map-set debates (get debate-id argument-data)
            (merge debate-data { total-votes: (+ (get total-votes debate-data) u1) })
          )
          false
        )
        
        ;; Reward voter
        (unwrap-panic (mint-tokens tx-sender voting-participation-reward))
        
        ;; Reward argument author for upvotes
        (if (is-eq vote-type "upvote")
          (unwrap-panic (mint-tokens (get author argument-data) upvote-reward))
          u0
        )
        
        ;; Update user stats
        (unwrap! (update-user-stats tx-sender "vote") err-not-registered)
        
        (ok true)
      )
      err-argument-not-found
    )
  )
)

;; Claim accumulated rewards (placeholder for future complex reward logic)
(define-public (claim-rewards)
  (match (map-get? users tx-sender)
    user-data
    (let
      (
        (bonus-reward u25000000)  ;; Activity bonus
      )
      (unwrap-panic (mint-tokens tx-sender bonus-reward))
      (ok bonus-reward)
    )
    err-not-registered
  )
)

;; Transfer tokens to another user
(define-public (transfer (recipient principal) (amount uint))
  (transfer-tokens tx-sender recipient amount)
)

;; Flag inappropriate content (community moderation)
(define-public (flag-argument (argument-id uint))
  (begin
    (asserts! (is-some (map-get? users tx-sender)) err-not-registered)
    (match (map-get? arguments argument-id)
      argument-data
      (begin
        (map-set arguments argument-id
          (merge argument-data { flagged: true })
        )
        (ok true)
      )
      err-argument-not-found
    )
  )
)

;; Resolve a debate (can be called by creator)
(define-public (resolve-debate (debate-id uint))
  (match (map-get? debates debate-id)
    debate-data
    (let
      (
        (is-creator (is-eq tx-sender (get creator debate-data)))
      )
      (asserts! is-creator err-unauthorized)
      (asserts! (not (get resolved debate-data)) err-already-claimed)
      
      ;; Mark as resolved
      (map-set debates debate-id
        (merge debate-data {
          status: "resolved",
          resolved: true
        })
      )
      
      ;; Return stake to creator if debate had engagement
      (if (> (get total-arguments debate-data) u2)
        (unwrap-panic (mint-tokens (get creator debate-data) (get stake-amount debate-data)))
        u0
      )
      
      (ok true)
    )
    err-debate-not-found
  )
)
