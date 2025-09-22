;; LootHunt - Adventure Smart Contract
;; A decentralized treasure hunting system on Stacks blockchain

;; Contract constants
(define-constant LOOT-KEEPER tx-sender)
(define-constant EXPEDITION-COST u1000000) ;; 1 STX in micro-STX
(define-constant MIN-ADVENTURERS u2)
(define-constant MAX-ADVENTURERS u100)
(define-constant GUILD-TAX-PERCENT u5) ;; 5% guild tax

;; Error constants
(define-constant ERR-NOT-KEEPER (err u100))
(define-constant ERR-ALREADY-JOINED (err u101))
(define-constant ERR-EXPEDITION-FULL (err u102))
(define-constant ERR-INSUFFICIENT-GOLD (err u103))
(define-constant ERR-NOT-ENOUGH-ADVENTURERS (err u104))
(define-constant ERR-HUNT-NOT-ACTIVE (err u105))
(define-constant ERR-GOLD-TRANSFER-FAILED (err u106))

;; Data variables
(define-data-var loot-map-id uint u0)
(define-data-var hunt-in-progress bool false)
(define-data-var total-loot-chest uint u0)
(define-data-var adventurer-count uint u0)
(define-data-var legendary-explorer principal 'SP000000000000000000002Q6VF78)

;; Data maps
(define-map expedition-members uint (list 100 principal))
(define-map adventurer-participation {loot-map: uint, explorer: principal} bool)
(define-map loot-chronicles uint {legendary-explorer: principal, gold-reward: uint, party-size: uint, discovery-time: uint})

;; Read-only functions
(define-read-only (get-expedition-status)
  {
    loot-map-id: (var-get loot-map-id),
    hunt-active: (var-get hunt-in-progress),
    loot-chest: (var-get total-loot-chest),
    adventurer-count: (var-get adventurer-count),
    expedition-cost: EXPEDITION-COST,
    max-adventurers: MAX-ADVENTURERS
  }
)

(define-read-only (get-current-adventurers)
  (default-to (list) (map-get? expedition-members (var-get loot-map-id)))
)

(define-read-only (has-explorer-joined (explorer principal))
  (default-to false (map-get? adventurer-participation {loot-map: (var-get loot-map-id), explorer: explorer}))
)

(define-read-only (get-loot-chronicle (map-id uint))
  (map-get? loot-chronicles map-id)
)

(define-read-only (get-expedition-cost)
  EXPEDITION-COST
)

;; Private functions
(define-private (add-adventurer-to-party (explorer principal))
  (let ((current-party (default-to (list) (map-get? expedition-members (var-get loot-map-id)))))
    (begin
      (map-set expedition-members (var-get loot-map-id) (unwrap! (as-max-len? (append current-party explorer) u100) (err u999)))
      (ok true)
    )
  )
)

(define-private (choose-legendary-explorer)
  (let (
    (adventurers (default-to (list) (map-get? expedition-members (var-get loot-map-id))))
    (party-size (var-get adventurer-count))
    (discovery-time (default-to u0 (get-block-info? time (- block-height u1))))
    (terrain-difficulty block-height)
    (fortune-seed (+ discovery-time terrain-difficulty (var-get total-loot-chest)))
    (chosen-index (mod fortune-seed party-size))
  )
    (unwrap-panic (element-at adventurers chosen-index))
  )
)

;; Public functions
(define-public (begin-new-expedition)
  (begin
    (asserts! (is-eq tx-sender LOOT-KEEPER) ERR-NOT-KEEPER)
    (asserts! (not (var-get hunt-in-progress)) ERR-HUNT-NOT-ACTIVE)
    (var-set loot-map-id (+ (var-get loot-map-id) u1))
    (var-set hunt-in-progress true)
    (var-set total-loot-chest u0)
    (var-set adventurer-count u0)
    (map-set expedition-members (var-get loot-map-id) (list))
    (ok true)
  )
)

(define-public (join-expedition)
  (let (
    (current-map (var-get loot-map-id))
    (current-party-size (var-get adventurer-count))
  )
    (asserts! (var-get hunt-in-progress) ERR-HUNT-NOT-ACTIVE)
    (asserts! (< current-party-size MAX-ADVENTURERS) ERR-EXPEDITION-FULL)
    (asserts! (not (has-explorer-joined tx-sender)) ERR-ALREADY-JOINED)
    
    ;; Transfer expedition cost from adventurer
    (try! (stx-transfer? EXPEDITION-COST tx-sender (as-contract tx-sender)))
    
    ;; Add adventurer to expedition
    (try! (add-adventurer-to-party tx-sender))
    (map-set adventurer-participation {loot-map: current-map, explorer: tx-sender} true)
    (var-set adventurer-count (+ current-party-size u1))
    (var-set total-loot-chest (+ (var-get total-loot-chest) EXPEDITION-COST))
    
    ;; Check if expedition should conclude
    (if (is-eq (+ current-party-size u1) MAX-ADVENTURERS)
      (begin
        (try! (conclude-expedition))
        (ok true)
      )
      (ok true)
    )
  )
)

(define-public (conclude-expedition)
  (let (
    (current-party-size (var-get adventurer-count))
    (loot-vault (var-get total-loot-chest))
    (guild-tax (/ (* loot-vault GUILD-TAX-PERCENT) u100))
    (explorer-reward (- loot-vault guild-tax))
    (chosen-explorer (choose-legendary-explorer))
  )
    (asserts! (var-get hunt-in-progress) ERR-HUNT-NOT-ACTIVE)
    (asserts! (>= current-party-size MIN-ADVENTURERS) ERR-NOT-ENOUGH-ADVENTURERS)
    
    ;; Set legendary explorer
    (var-set legendary-explorer chosen-explorer)
    
    ;; Transfer reward to chosen explorer
    (try! (as-contract (stx-transfer? explorer-reward tx-sender chosen-explorer)))
    
    ;; Transfer guild tax to loot keeper
    (try! (as-contract (stx-transfer? guild-tax tx-sender LOOT-KEEPER)))
    
    ;; Record expedition in chronicles
    (map-set loot-chronicles (var-get loot-map-id) {
      legendary-explorer: chosen-explorer,
      gold-reward: explorer-reward,
      party-size: current-party-size,
      discovery-time: (unwrap-panic (get-block-info? time block-height))
    })
    
    ;; Reset expedition state
    (var-set hunt-in-progress false)
    (var-set total-loot-chest u0)
    (var-set adventurer-count u0)
    
    (ok chosen-explorer)
  )
)

(define-public (force-conclude-expedition)
  (begin
    (asserts! (is-eq tx-sender LOOT-KEEPER) ERR-NOT-KEEPER)
    (conclude-expedition)
  )
)

;; Emergency functions
(define-public (emergency-halt)
  (begin
    (asserts! (is-eq tx-sender LOOT-KEEPER) ERR-NOT-KEEPER)
    (var-set hunt-in-progress false)
    (ok true)
  )
)

(define-public (emergency-vault-recovery)
  (let ((vault-balance (stx-get-balance (as-contract tx-sender))))
    (asserts! (is-eq tx-sender LOOT-KEEPER) ERR-NOT-KEEPER)
    (asserts! (not (var-get hunt-in-progress)) ERR-HUNT-NOT-ACTIVE)
    (try! (as-contract (stx-transfer? vault-balance tx-sender LOOT-KEEPER)))
    (ok vault-balance)
  )
)

;; Initialize contract
(var-set hunt-in-progress false)