;; ReputationVault - Decentralized Reputation Management System on Stacks
;; A comprehensive reputation system that tracks user credibility across platforms

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u300))
(define-constant ERR_INVALID_RATING (err u301))
(define-constant ERR_SELF_RATING (err u302))
(define-constant ERR_USER_NOT_FOUND (err u303))
(define-constant ERR_DUPLICATE_RATING (err u304))
(define-constant ERR_INSUFFICIENT_STAKE (err u305))

;; Minimum stake required to submit ratings (in microSTX)
(define-constant MIN_STAKE_AMOUNT u1000000) ;; 1 STX

;; Data Variables
(define-data-var contract-owner principal CONTRACT_OWNER)
(define-data-var total-users uint u0)

;; Data Maps
(define-map user-profiles 
    { user: principal }
    {
        reputation-score: uint,
        rating-count: uint,
        stake-balance: uint,
        registration-height: uint,
        verification-status: bool
    }
)

(define-map reputation-ratings
    { rater: principal, rated-user: principal }
    {
        rating: uint,
        stake-amount: uint,
        height-recorded: uint,
        rating-category: (string-ascii 50)
    }
)

(define-map platform-integrations
    { platform: (string-ascii 50) }
    {
        integration-status: bool,
        reputation-weight: uint,
        platform-manager: principal
    }
)

;; Public Functions

;; Register a new user profile in the reputation system
(define-public (create-user-profile)
    (let ((caller tx-sender))
        (asserts! (is-none (map-get? user-profiles { user: caller })) ERR_UNAUTHORIZED)
        (map-set user-profiles
            { user: caller }
            {
                reputation-score: u5000, ;; Start with neutral reputation (5000 out of 10000)
                rating-count: u0,
                stake-balance: u0,
                registration-height: stacks-block-height,
                verification-status: false
            }
        )
        (var-set total-users (+ (var-get total-users) u1))
        (ok true)
    )
)

;; Submit a reputation rating for another user
(define-public (submit-reputation-rating (rated-user principal) (rating uint) (rating-category (string-ascii 50)))
    (let (
        (caller tx-sender)
        (stake-balance (stx-get-balance caller))
    )
        ;; Validation checks
        (asserts! (not (is-eq caller rated-user)) ERR_SELF_RATING)
        (asserts! (and (>= rating u1) (<= rating u10)) ERR_INVALID_RATING)
        (asserts! (>= stake-balance MIN_STAKE_AMOUNT) ERR_INSUFFICIENT_STAKE)
        (asserts! (is-some (map-get? user-profiles { user: rated-user })) ERR_USER_NOT_FOUND)
        (asserts! (is-none (map-get? reputation-ratings { rater: caller, rated-user: rated-user })) ERR_DUPLICATE_RATING)
        
        ;; Store the reputation rating
        (map-set reputation-ratings
            { rater: caller, rated-user: rated-user }
            {
                rating: rating,
                stake-amount: MIN_STAKE_AMOUNT,
                height-recorded: stacks-block-height,
                rating-category: rating-category
            }
        )
        
        ;; Update rated user's profile
        (match (map-get? user-profiles { user: rated-user })
            user-data (begin
                (map-set user-profiles
                    { user: rated-user }
                    {
                        reputation-score: (calculate-new-reputation 
                            (get reputation-score user-data)
                            (get rating-count user-data)
                            rating
                        ),
                        rating-count: (+ (get rating-count user-data) u1),
                        stake-balance: (+ (get stake-balance user-data) MIN_STAKE_AMOUNT),
                        registration-height: (get registration-height user-data),
                        verification-status: (get verification-status user-data)
                    }
                )
                true
            )
            false
        )
        
        ;; Ensure the user profile was updated successfully
        (asserts! (match (map-get? user-profiles { user: rated-user })
            user-data true
            false
        ) ERR_USER_NOT_FOUND)
        
        (ok true)
    )
)

;; Verify a user profile (only contract owner or platform managers)
(define-public (verify-user-profile (user principal))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
        (asserts! (is-some (map-get? user-profiles { user: user })) ERR_USER_NOT_FOUND)
        
        (match (map-get? user-profiles { user: user })
            user-data (begin
                (map-set user-profiles
                    { user: user }
                    (merge user-data { verification-status: true })
                )
                true
            )
            false
        )
        
        ;; Ensure the user profile was updated successfully
        (asserts! (is-some (map-get? user-profiles { user: user })) ERR_USER_NOT_FOUND)
        (ok true)
    )
)

;; Add or update platform integration
(define-public (register-platform (platform (string-ascii 50)) (platform-manager principal) (weight uint))
    (begin
        (asserts! (is-eq tx-sender (var-get contract-owner)) ERR_UNAUTHORIZED)
        (map-set platform-integrations
            { platform: platform }
            {
                integration-status: true,
                reputation-weight: weight,
                platform-manager: platform-manager
            }
        )
        (ok true)
    )
)

;; Private Functions

;; Calculate updated reputation score using weighted average
(define-private (calculate-new-reputation (current-reputation uint) (rating-count uint) (new-rating uint))
    (let (
        (weighted-current (* current-reputation rating-count))
        (scaled-new-rating (* new-rating u1000)) ;; Scale rating to 1000-10000 range
        (updated-count (+ rating-count u1))
    )
        (/ (+ weighted-current scaled-new-rating) updated-count)
    )
)

;; Read-only Functions

;; Get user's reputation profile
(define-read-only (get-user-profile (user principal))
    (map-get? user-profiles { user: user })
)

;; Get reputation rating between two users
(define-read-only (get-reputation-rating (rater principal) (rated-user principal))
    (map-get? reputation-ratings { rater: rater, rated-user: rated-user })
)

;; Get total number of registered users
(define-read-only (get-total-users)
    (var-get total-users)
)

;; Check if user profile is verified
(define-read-only (is-user-verified (user principal))
    (match (map-get? user-profiles { user: user })
        user-data (get verification-status user-data)
        false
    )
)

;; Get reputation score as percentage (0-100)
(define-read-only (get-reputation-percentage (user principal))
    (match (map-get? user-profiles { user: user })
        user-data (/ (get reputation-score user-data) u100)
        u0
    )
)

;; Get platform integration details
(define-read-only (get-platform-info (platform (string-ascii 50)))
    (map-get? platform-integrations { platform: platform })
)