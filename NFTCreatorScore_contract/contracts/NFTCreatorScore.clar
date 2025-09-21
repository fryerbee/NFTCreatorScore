
;; title: NFTCreatorScore
;; version: 1.0.0
;; summary: Address reputation system smart contract for NFT creator authenticity and quality rating
;; description: This contract tracks and manages reputation scores for NFT creators based on
;;              authenticity verification, quality ratings, and community feedback.

;; traits
;;

;; token definitions
;;

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-OWNER-ONLY (err u100))
(define-constant ERR-NOT-AUTHORIZED (err u101))
(define-constant ERR-INVALID-SCORE (err u102))
(define-constant ERR-CREATOR-NOT-FOUND (err u103))
(define-constant ERR-ALREADY-RATED (err u104))
(define-constant ERR-INVALID-RATING (err u105))

;; Score bounds
(define-constant MIN-SCORE u0)
(define-constant MAX-SCORE u100)
(define-constant DEFAULT-SCORE u50)

;; data vars
(define-data-var total-creators uint u0)
(define-data-var contract-paused bool false)

;; data maps
;; Main creator score tracking
(define-map creator-scores
  { creator: principal }
  {
    authenticity-score: uint,
    quality-score: uint,
    total-ratings: uint,
    verified: bool,
    registration-block: uint
  }
)

;; Individual ratings from raters to creators
(define-map creator-ratings
  { rater: principal, creator: principal }
  {
    authenticity-rating: uint,
    quality-rating: uint,
    rating-block: uint
  }
)

;; Authorized verifiers who can mark creators as verified
(define-map authorized-verifiers
  { verifier: principal }
  { authorized: bool }
)

;; Creator metadata
(define-map creator-metadata
  { creator: principal }
  {
    name: (string-ascii 50),
    bio: (string-ascii 200),
    website: (string-ascii 100)
  }
)

;; public functions

;; Register a new creator with default scores
(define-public (register-creator (name (string-ascii 50)) (bio (string-ascii 200)) (website (string-ascii 100)))
  (let
    (
      (creator tx-sender)
      (current-block block-height)
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? creator-scores { creator: creator })) ERR-INVALID-SCORE)

    ;; Register creator with default scores
    (map-set creator-scores
      { creator: creator }
      {
        authenticity-score: DEFAULT-SCORE,
        quality-score: DEFAULT-SCORE,
        total-ratings: u0,
        verified: false,
        registration-block: current-block
      }
    )

    ;; Set creator metadata
    (map-set creator-metadata
      { creator: creator }
      {
        name: name,
        bio: bio,
        website: website
      }
    )

    ;; Increment total creators
    (var-set total-creators (+ (var-get total-creators) u1))

    (ok true)
  )
)

;; Rate a creator (both authenticity and quality)
(define-public (rate-creator (creator principal) (authenticity-rating uint) (quality-rating uint))
  (let
    (
      (rater tx-sender)
      (current-block block-height)
      (existing-rating (map-get? creator-ratings { rater: rater, creator: creator }))
      (creator-data (unwrap! (map-get? creator-scores { creator: creator }) ERR-CREATOR-NOT-FOUND))
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (and (>= authenticity-rating MIN-SCORE) (<= authenticity-rating MAX-SCORE)) ERR-INVALID-RATING)
    (asserts! (and (>= quality-rating MIN-SCORE) (<= quality-rating MAX-SCORE)) ERR-INVALID-RATING)
    (asserts! (not (is-eq rater creator)) ERR-NOT-AUTHORIZED)
    (asserts! (is-none existing-rating) ERR-ALREADY-RATED)

    ;; Store the individual rating
    (map-set creator-ratings
      { rater: rater, creator: creator }
      {
        authenticity-rating: authenticity-rating,
        quality-rating: quality-rating,
        rating-block: current-block
      }
    )

    ;; Update creator's aggregate scores
    (let
      (
        (total-ratings (get total-ratings creator-data))
        (current-auth-score (get authenticity-score creator-data))
        (current-quality-score (get quality-score creator-data))
        (new-total-ratings (+ total-ratings u1))
        ;; Calculate new weighted average scores
        (new-auth-score (/ (+ (* current-auth-score total-ratings) authenticity-rating) new-total-ratings))
        (new-quality-score (/ (+ (* current-quality-score total-ratings) quality-rating) new-total-ratings))
      )

      (map-set creator-scores
        { creator: creator }
        (merge creator-data {
          authenticity-score: new-auth-score,
          quality-score: new-quality-score,
          total-ratings: new-total-ratings
        })
      )
    )

    (ok true)
  )
)

;; Verify a creator (only authorized verifiers)
(define-public (verify-creator (creator principal))
  (let
    (
      (verifier tx-sender)
      (creator-data (unwrap! (map-get? creator-scores { creator: creator }) ERR-CREATOR-NOT-FOUND))
      (verifier-auth (default-to { authorized: false } (map-get? authorized-verifiers { verifier: verifier })))
    )
    (asserts! (not (var-get contract-paused)) ERR-NOT-AUTHORIZED)
    (asserts! (or (is-eq verifier CONTRACT-OWNER) (get authorized verifier-auth)) ERR-NOT-AUTHORIZED)

    (map-set creator-scores
      { creator: creator }
      (merge creator-data { verified: true })
    )

    (ok true)
  )
)

;; Add authorized verifier (owner only)
(define-public (add-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (map-set authorized-verifiers
      { verifier: verifier }
      { authorized: true }
    )
    (ok true)
  )
)

;; Remove authorized verifier (owner only)
(define-public (remove-verifier (verifier principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (map-set authorized-verifiers
      { verifier: verifier }
      { authorized: false }
    )
    (ok true)
  )
)

;; Pause/unpause contract (owner only)
(define-public (set-contract-paused (paused bool))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-OWNER-ONLY)
    (var-set contract-paused paused)
    (ok true)
  )
)

;; read only functions

;; Get creator scores and verification status
(define-read-only (get-creator-score (creator principal))
  (map-get? creator-scores { creator: creator })
)

;; Get creator metadata
(define-read-only (get-creator-metadata (creator principal))
  (map-get? creator-metadata { creator: creator })
)

;; Get individual rating between rater and creator
(define-read-only (get-rating (rater principal) (creator principal))
  (map-get? creator-ratings { rater: rater, creator: creator })
)

;; Check if a verifier is authorized
(define-read-only (is-authorized-verifier (verifier principal))
  (default-to false (get authorized (map-get? authorized-verifiers { verifier: verifier })))
)

;; Get total number of registered creators
(define-read-only (get-total-creators)
  (var-get total-creators)
)

;; Check if contract is paused
(define-read-only (is-contract-paused)
  (var-get contract-paused)
)

;; Get overall reputation score (average of authenticity and quality)
(define-read-only (get-overall-reputation (creator principal))
  (match (map-get? creator-scores { creator: creator })
    creator-data
    (let
      (
        (auth-score (get authenticity-score creator-data))
        (quality-score (get quality-score creator-data))
        (overall-score (/ (+ auth-score quality-score) u2))
      )
      (some {
        overall-score: overall-score,
        authenticity-score: auth-score,
        quality-score: quality-score,
        verified: (get verified creator-data),
        total-ratings: (get total-ratings creator-data)
      })
    )
    none
  )
)

;; Check if creator is registered
(define-read-only (is-creator-registered (creator principal))
  (is-some (map-get? creator-scores { creator: creator }))
)

;; private functions

;; Helper function to validate score bounds
(define-private (is-valid-score (score uint))
  (and (>= score MIN-SCORE) (<= score MAX-SCORE))
)
