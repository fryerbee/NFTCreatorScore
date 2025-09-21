# NFTCreatorScore

NFTCreatorScore is an address reputation system smart contract for NFT creator authenticity and quality rating on the Stacks blockchain. This contract enables community-driven assessment of NFT creators through a transparent scoring mechanism that tracks authenticity verification and quality ratings.

## Features

- **Creator Registration**: NFT creators can register with metadata including name, bio, and website
- **Dual Rating System**: Separate scoring for authenticity and quality (0-100 scale)
- **Community Ratings**: Any user can rate creators (excluding self-rating)
- **Verification System**: Authorized verifiers can mark creators as verified
- **Weighted Averages**: Scores are calculated using weighted averages of all ratings
- **Access Control**: Owner-controlled verifier management and contract pause functionality
- **Comprehensive Queries**: Read-only functions for retrieving scores, metadata, and reputation data

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity v2
- **Epoch**: 2.5
- **Score Range**: 0-100 (uint)
- **Default Score**: 50 for new creators
- **Contract Version**: 1.0.0

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) CLI tool
- Node.js and npm (for development dependencies)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd NFTCreatorScore
```

2. Navigate to the contract directory:
```bash
cd NFTCreatorScore_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Register as a Creator

```clarity
(contract-call? .NFTCreatorScore register-creator
  "Alice Johnson"
  "Digital artist specializing in abstract NFT collections"
  "https://alicejohnson.art")
```

### Rate a Creator

```clarity
(contract-call? .NFTCreatorScore rate-creator
  'SP1ABC123DEF456...  ;; creator principal
  u85                  ;; authenticity rating (0-100)
  u92)                 ;; quality rating (0-100)
```

### Verify a Creator (Authorized Verifiers Only)

```clarity
(contract-call? .NFTCreatorScore verify-creator 'SP1ABC123DEF456...)
```

### Query Creator Reputation

```clarity
(contract-call? .NFTCreatorScore get-overall-reputation 'SP1ABC123DEF456...)
```

## Contract Functions

### Public Functions

#### Creator Management

- **`register-creator`** `(name bio website) -> (response bool uint)`
  - Registers a new creator with metadata and default scores (50/50)
  - Parameters: name (string-ascii 50), bio (string-ascii 200), website (string-ascii 100)

- **`rate-creator`** `(creator authenticity-rating quality-rating) -> (response bool uint)`
  - Allows users to rate a creator's authenticity and quality
  - Parameters: creator (principal), authenticity-rating (uint 0-100), quality-rating (uint 0-100)
  - Restrictions: Cannot rate yourself, cannot rate same creator twice

#### Verification System

- **`verify-creator`** `(creator) -> (response bool uint)`
  - Marks a creator as verified (authorized verifiers only)
  - Parameters: creator (principal)

- **`add-verifier`** `(verifier) -> (response bool uint)`
  - Adds an authorized verifier (contract owner only)
  - Parameters: verifier (principal)

- **`remove-verifier`** `(verifier) -> (response bool uint)`
  - Removes an authorized verifier (contract owner only)
  - Parameters: verifier (principal)

#### Contract Administration

- **`set-contract-paused`** `(paused) -> (response bool uint)`
  - Pauses or unpauses the contract (owner only)
  - Parameters: paused (bool)

### Read-Only Functions

#### Creator Information

- **`get-creator-score`** `(creator) -> (optional {authenticity-score: uint, quality-score: uint, total-ratings: uint, verified: bool, registration-block: uint})`
  - Returns comprehensive creator score data

- **`get-creator-metadata`** `(creator) -> (optional {name: string-ascii, bio: string-ascii, website: string-ascii})`
  - Returns creator metadata

- **`get-overall-reputation`** `(creator) -> (optional {overall-score: uint, authenticity-score: uint, quality-score: uint, verified: bool, total-ratings: uint})`
  - Returns calculated overall reputation (average of authenticity and quality scores)

#### Rating Information

- **`get-rating`** `(rater creator) -> (optional {authenticity-rating: uint, quality-rating: uint, rating-block: uint})`
  - Returns specific rating between a rater and creator

#### System Information

- **`is-authorized-verifier`** `(verifier) -> bool`
  - Checks if an address is an authorized verifier

- **`get-total-creators`** `() -> uint`
  - Returns total number of registered creators

- **`is-contract-paused`** `() -> bool`
  - Returns contract pause status

- **`is-creator-registered`** `(creator) -> bool`
  - Checks if a creator is registered

## Deployment Guide

### Local Development (Clarinet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
::deploy_contracts
```

3. Interact with contract:
```clarity
(contract-call? .NFTCreatorScore get-total-creators)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `settings/Mainnet.toml`

2. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

## Security Notes

### Access Controls

- **Contract Owner**: Has exclusive rights to add/remove verifiers and pause the contract
- **Authorized Verifiers**: Can verify creators but cannot modify scores
- **Public Users**: Can register as creators and rate other creators

### Security Features

- **Pause Mechanism**: Contract owner can pause all operations in emergency situations
- **Self-Rating Prevention**: Users cannot rate themselves
- **Double-Rating Prevention**: Each user can only rate a specific creator once
- **Score Bounds Validation**: All ratings must be within 0-100 range
- **Weighted Average Scoring**: Prevents score manipulation through iterative improvements

### Potential Considerations

- **Sybil Attacks**: The contract doesn't prevent creation of multiple accounts for rating manipulation
- **Verifier Centralization**: Verification depends on authorized verifiers selected by contract owner
- **Immutable Ratings**: Once submitted, ratings cannot be modified or removed
- **Gas Costs**: Complex score calculations may result in higher transaction costs

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-OWNER-ONLY | Operation restricted to contract owner |
| u101 | ERR-NOT-AUTHORIZED | Insufficient permissions |
| u102 | ERR-INVALID-SCORE | Score outside valid range |
| u103 | ERR-CREATOR-NOT-FOUND | Creator not registered |
| u104 | ERR-ALREADY-RATED | User has already rated this creator |
| u105 | ERR-INVALID-RATING | Rating outside valid range (0-100) |

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.