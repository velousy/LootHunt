# LootHunt 🏴‍☠️

A decentralized treasure hunting adventure game built on the Stacks blockchain. Join expeditions, hunt for loot, and compete to become the legendary explorer who claims the treasure chest!

## 🎮 Overview

LootHunt is a blockchain-based adventure game where players join expeditions by paying an entry fee in STX. Once enough adventurers have joined, the expedition concludes and one lucky participant is randomly selected to receive the majority of the treasure chest, minus a small guild tax.

### Key Features

- **Decentralized Expeditions**: No central authority controls the game outcomes
- **Fair Random Selection**: Uses blockchain data for provably fair winner selection  
- **Automatic Payouts**: Smart contract handles all reward distribution
- **Expedition Chronicles**: Permanent record of all past adventures
- **Emergency Controls**: Safety mechanisms for contract management

## 🎯 How It Works

1. **Expedition Launch**: The Treasure Keeper starts a new expedition
2. **Join Adventure**: Players pay 1 STX to join the current expedition
3. **Automatic Conclusion**: When 100 adventurers join OR the Treasure Keeper manually concludes
4. **Winner Selection**: One participant is randomly chosen using blockchain entropy
5. **Reward Distribution**: Winner gets ~95% of the pot, 5% goes to guild tax
6. **Chronicle Recording**: The adventure is permanently recorded on-chain

## 🔧 Contract Details

### Constants

| Constant | Value | Description |
|----------|--------|-------------|
| `EXPEDITION-COST` | 1,000,000 µSTX | Entry fee (1 STX) |
| `MIN-ADVENTURERS` | 2 | Minimum players to conclude |
| `MAX-ADVENTURERS` | 100 | Maximum party size |
| `GUILD-TAX-PERCENT` | 5% | Tax taken by Treasure Keeper |

### Core Functions

#### Public Functions

**`begin-new-expedition()`**
- **Caller**: Treasure Keeper only
- **Purpose**: Starts a new treasure hunt
- **Prerequisites**: No active expedition

**`join-expedition()`**
- **Caller**: Any user
- **Cost**: 1 STX
- **Purpose**: Join the current expedition
- **Auto-triggers**: Expedition conclusion at max capacity

**`conclude-expedition()`**
- **Caller**: Anyone (when conditions met)
- **Purpose**: End expedition and select winner
- **Conditions**: 2+ adventurers, active expedition

**`force-conclude-expedition()`**
- **Caller**: Treasure Keeper only
- **Purpose**: Manually end expedition early

#### Read-Only Functions

**`get-expedition-status()`**
- Returns current expedition details (ID, status, treasure chest, participant count)

**`get-current-adventurers()`**
- Lists all participants in current expedition

**`has-explorer-joined(explorer)`**
- Checks if a specific address has joined current expedition

**`get-treasure-chronicle(map-id)`**
- Retrieves historical expedition record

**`get-expedition-cost()`**
- Returns the current STX cost to join

### Winner Selection Algorithm

The contract uses a deterministic but unpredictable method to select winners:

```clarity
fortune-seed = discovery-time + terrain-difficulty + total-treasure-chest
chosen-index = fortune-seed % party-size
```

This combines:
- **Discovery Time**: Block timestamp (unpredictable when expedition starts)
- **Terrain Difficulty**: Current block height (constantly changing)
- **Total Treasure**: Accumulated STX from all participants

## 🚀 Deployment & Usage

### Prerequisites

- Stacks blockchain node access
- Clarity CLI tools
- STX tokens for testing/deployment

### Deployment Steps

1. **Clone Repository**
   ```bash
   git clone <repository-url>
   cd loothunt
   ```

2. **Deploy Contract**
   ```bash
   clarinet deploy --mainnet # or --testnet
   ```

3. **Verify Deployment**
   ```bash
   clarinet console
   ```

### Interacting with Contract

#### Starting an Expedition (Treasure Keeper)
```clarity
(contract-call? .loothunt begin-new-expedition)
```

#### Joining an Expedition (Players)
```clarity
(contract-call? .loothunt join-expedition)
```

#### Checking Status
```clarity
(contract-call? .loothunt get-expedition-status)
```

## 📊 Game Economics

### Revenue Model
- **Entry Fee**: 1 STX per adventurer
- **Guild Tax**: 5% of total pot
- **Winner Reward**: 95% of total pot

### Example Scenario
- 50 adventurers join (50 STX total pot)
- Guild tax: 2.5 STX → Treasure Keeper
- Winner reward: 47.5 STX → Lucky adventurer
- Expected value per player: ~0.95 STX (95% return rate)

## 🛡️ Security Features

### Access Controls
- **Treasure Keeper**: Can start expeditions and emergency halt
- **Players**: Can only join active expeditions once
- **Public**: Can view all expedition data and conclude when conditions met

### Safety Mechanisms
- **Emergency Halt**: Immediate expedition stopping
- **Vault Recovery**: Rescue funds if no active expedition
- **Double-join Prevention**: Users can't join same expedition twice
- **Minimum Participants**: Ensures fair competition

### Potential Risks
- **MEV Attacks**: Block producers could potentially influence randomness
- **Griefing**: Treasure Keeper could halt expeditions (mitigated by vault recovery)
- **Smart Contract Bugs**: Always audit before mainnet deployment

## 🎲 Randomness & Fairness

The contract uses on-chain data for randomness, making it:
- **Transparent**: All inputs visible on blockchain
- **Verifiable**: Anyone can verify winner selection
- **Deterministic**: Same inputs always produce same output

**Note**: While deterministic, the randomness source combines unpredictable elements that make manipulation extremely difficult for normal users.

## 🏆 Expedition Chronicles

Every completed expedition is permanently recorded with:
- **Legendary Explorer**: Winner's address
- **Gold Reward**: Amount won (in µSTX)
- **Party Size**: Number of participants  
- **Discovery Time**: Block timestamp of conclusion

Access historical records:
```clarity
(contract-call? .loothunt get-treasure-chronicle u1) ;; First expedition
```

## 🔍 Testing

### Unit Testing
```bash
clarinet test
```

### Integration Testing
```bash
clarinet integrate
```

### Test Scenarios
- Single player expedition (should fail)
- Full capacity expedition (auto-conclusion)
- Manual conclusion by Treasure Keeper
- Emergency halt functionality
- Vault recovery after halt

## 📈 Future Enhancements

### Potential Features
- **Multiple Treasure Classes**: Different entry fees and rewards
- **Guild Membership**: Reduced fees for members
- **Expedition Themes**: Seasonal or special events
- **Leaderboards**: Track most successful adventurers
- **NFT Integration**: Proof of participation tokens

### Scalability Considerations
- **Gas Optimization**: Reduce transaction costs
- **Batch Operations**: Handle multiple actions efficiently
- **Layer 2 Integration**: Explore Stacks layer 2 solutions

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push branch (`git push origin feature/amazing-feature`)
5. Open Pull Request
