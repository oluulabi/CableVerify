# CableVerify

A blockchain-based NFT verification system for fiber optic cable segments built on the Stacks blockchain using Clarity smart contracts. CableVerify provides immutable, on-chain quality assurance and manufacturing verification for fiber optic cables through SIP-009 compliant NFTs.

## Overview

CableVerify transforms physical fiber optic cable segments into verifiable digital assets by issuing unique NFTs that contain comprehensive manufacturing data and quality test results. This creates an immutable audit trail for cable certification, quality assurance, and supply chain transparency.

## Features

- **NFT-Based Cable Tracking**: Each fiber optic cable segment is represented as a unique NFT with comprehensive metadata
- **Manufacturing Verification**: Authorized manufacturers can mint NFTs with detailed production information
- **Quality Assurance**: Authorized inspectors can record quality test results on-chain
- **Role-Based Access Control**: Separate authorization systems for manufacturers and inspectors
- **Comprehensive Metadata**: Track cable type, length, quality grade, batch number, and certification standards
- **Quality Test Records**: Record signal loss, tensile strength, temperature ratings, and pass/fail status
- **Transfer and Burn Capabilities**: Support for cable ownership transfers and decommissioning
- **SIP-009 Compliance**: Implements the Stacks NFT standard for compatibility

## Technical Specifications

### Smart Contract Details

- **Language**: Clarity 3
- **Blockchain**: Stacks
- **NFT Standard**: SIP-009 compliant
- **Contract Name**: CableVerify
- **Version**: 1.0.0

### Data Structures

#### Cable Metadata
Each cable segment NFT stores:
- `manufacturer`: Principal address of the authorized manufacturer
- `manufacturing-date`: Block height when the cable was minted
- `cable-type`: Type of fiber optic cable (max 50 characters)
- `length-meters`: Cable length in meters
- `quality-grade`: Quality classification (max 20 characters)
- `batch-number`: Manufacturing batch identifier (max 50 characters)
- `certification-standard`: Applicable certification standard (max 50 characters)

#### Quality Test Results
Quality inspections record:
- `signal-loss-db`: Signal loss measurement in decibels
- `tensile-strength`: Tensile strength measurement
- `temperature-rating`: Temperature rating (supports negative values)
- `tested-date`: Block height when the test was performed
- `inspector`: Principal address of the authorized inspector
- `passed`: Boolean indicating pass/fail status

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI
- Node.js (v16 or higher)
- npm or yarn package manager

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CableVerify
```

2. Install dependencies:
```bash
cd CableVerify_contract
npm install
```

3. Verify the installation:
```bash
clarinet --version
```

### Running Tests

Execute the test suite:
```bash
npm test
```

Run tests with coverage and cost analysis:
```bash
npm run test:report
```

Run tests in watch mode:
```bash
npm run test:watch
```

## Usage Examples

### Initialize the Contract

The contract owner must initialize the contract first:

```clarity
(contract-call? .CableVerify initialize)
```

### Add Authorized Manufacturer

Only the contract owner can authorize manufacturers:

```clarity
(contract-call? .CableVerify add-manufacturer 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Mint a Cable Segment NFT

Authorized manufacturers can mint new cable segment NFTs:

```clarity
(contract-call? .CableVerify mint-cable-segment
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; recipient
    "SM-G652D"                                    ;; cable-type
    u1000                                         ;; length-meters
    "A+"                                          ;; quality-grade
    "BATCH-2024-001"                              ;; batch-number
    "ISO/IEC 11801"                               ;; certification-standard
)
```

### Record Quality Test

Authorized inspectors can record quality test results:

```clarity
(contract-call? .CableVerify record-quality-test
    u1           ;; token-id
    u3           ;; signal-loss-db
    u50000       ;; tensile-strength
    25           ;; temperature-rating
    true         ;; passed
)
```

### Query Cable Metadata

Retrieve cable segment information:

```clarity
(contract-call? .CableVerify get-cable-metadata u1)
```

### Query Quality Test Results

Retrieve quality test data:

```clarity
(contract-call? .CableVerify get-quality-test u1)
```

### Transfer Cable Ownership

Transfer a cable segment NFT to a new owner:

```clarity
(contract-call? .CableVerify transfer
    u1                                             ;; token-id
    tx-sender                                      ;; sender
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7   ;; recipient
)
```

### Burn a Cable Segment

Decommission a cable by burning its NFT:

```clarity
(contract-call? .CableVerify burn u1)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**`initialize`**
- Description: Initializes the contract and authorizes the deployer as both manufacturer and inspector
- Access: Contract owner only
- Returns: `(response bool uint)`

**`add-manufacturer (manufacturer principal)`**
- Description: Authorizes a principal to mint cable segment NFTs
- Access: Contract owner only
- Parameters:
  - `manufacturer`: Principal address to authorize
- Returns: `(response bool uint)`

**`remove-manufacturer (manufacturer principal)`**
- Description: Revokes manufacturer authorization
- Access: Contract owner only
- Parameters:
  - `manufacturer`: Principal address to deauthorize
- Returns: `(response bool uint)`

**`add-inspector (inspector principal)`**
- Description: Authorizes a principal to record quality tests
- Access: Contract owner only
- Parameters:
  - `inspector`: Principal address to authorize
- Returns: `(response bool uint)`

**`remove-inspector (inspector principal)`**
- Description: Revokes inspector authorization
- Access: Contract owner only
- Parameters:
  - `inspector`: Principal address to deauthorize
- Returns: `(response bool uint)`

#### Core Functions

**`mint-cable-segment`**
- Description: Mints a new cable segment NFT with metadata
- Access: Authorized manufacturers only
- Parameters:
  - `recipient`: Principal to receive the NFT
  - `cable-type`: Type of fiber optic cable
  - `length-meters`: Cable length in meters
  - `quality-grade`: Quality classification
  - `batch-number`: Manufacturing batch identifier
  - `certification-standard`: Certification standard
- Returns: `(response uint uint)` - Token ID on success

**`record-quality-test`**
- Description: Records quality test results for a cable segment
- Access: Authorized inspectors only
- Parameters:
  - `token-id`: ID of the cable segment NFT
  - `signal-loss-db`: Signal loss measurement
  - `tensile-strength`: Tensile strength measurement
  - `temperature-rating`: Temperature rating
  - `passed`: Boolean pass/fail status
- Returns: `(response bool uint)`

**`transfer (token-id uint) (sender principal) (recipient principal)`**
- Description: Transfers a cable segment NFT
- Access: Token owner only
- Parameters:
  - `token-id`: ID of the NFT to transfer
  - `sender`: Current owner
  - `recipient`: New owner
- Returns: `(response bool uint)`

**`burn (token-id uint)`**
- Description: Burns a cable segment NFT (for decommissioned cables)
- Access: Token owner only
- Parameters:
  - `token-id`: ID of the NFT to burn
- Returns: `(response bool uint)`

### Read-Only Functions

**`get-last-token-id`**
- Description: Returns the most recently minted token ID
- Returns: `(response uint uint)`

**`get-owner (token-id uint)`**
- Description: Returns the owner of a cable segment
- Parameters:
  - `token-id`: ID of the NFT
- Returns: `(response (optional principal) uint)`

**`get-cable-metadata (token-id uint)`**
- Description: Returns the metadata for a cable segment
- Parameters:
  - `token-id`: ID of the NFT
- Returns: `(response (optional {...}) uint)`

**`get-quality-test (token-id uint)`**
- Description: Returns quality test results for a cable segment
- Parameters:
  - `token-id`: ID of the NFT
- Returns: `(response (optional {...}) uint)`

**`is-authorized-manufacturer (manufacturer principal)`**
- Description: Checks if a principal is an authorized manufacturer
- Parameters:
  - `manufacturer`: Principal to check
- Returns: `bool`

**`is-authorized-inspector (inspector principal)`**
- Description: Checks if a principal is an authorized inspector
- Parameters:
  - `inspector`: Principal to check
- Returns: `bool`

**`get-token-uri (token-id uint)`**
- Description: Returns the token URI (currently returns none)
- Parameters:
  - `token-id`: ID of the NFT
- Returns: `(response (optional (string-ascii 256)) uint)`

## Error Codes

The contract defines the following error codes:

- `u100`: `err-owner-only` - Action restricted to contract owner
- `u101`: `err-not-token-owner` - Action restricted to token owner
- `u102`: `err-token-exists` - Token already exists
- `u103`: `err-token-not-found` - Token does not exist
- `u104`: `err-not-authorized` - Caller lacks required authorization
- `u105`: `err-invalid-manufacturer` - Invalid manufacturer

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
cd CableVerify_contract
clarinet console
```

2. Deploy and initialize the contract:
```clarity
(contract-call? .CableVerify initialize)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p <deployment-plan>
```

3. Initialize the contract after deployment

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Thoroughly test all functionality on testnet first

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply -p <deployment-plan>
```

4. Initialize the contract and configure initial manufacturers/inspectors

## Security Notes

### Access Control

- **Contract Owner**: Has exclusive rights to add/remove manufacturers and inspectors. The contract owner is set to `tx-sender` at deployment and cannot be changed.
- **Manufacturers**: Can only mint new cable segment NFTs. Cannot modify existing NFTs or quality test data.
- **Inspectors**: Can only record quality test results. Cannot mint NFTs or transfer tokens.
- **Token Owners**: Can transfer or burn their tokens but cannot modify metadata.

### Best Practices

1. **Authorization Management**:
   - Carefully vet all principals before granting manufacturer or inspector authorization
   - Regularly audit the list of authorized manufacturers and inspectors
   - Remove authorization immediately if a principal is compromised

2. **Data Integrity**:
   - All metadata is immutable once recorded
   - Quality test results can be updated but previous results are overwritten
   - Consider off-chain backup of quality test history if needed

3. **Token Management**:
   - Burned tokens cannot be recovered
   - Transfers require explicit sender verification to prevent unauthorized transfers
   - Token IDs are sequential and cannot be reused after burning

4. **Deployment Security**:
   - Initialize the contract immediately after deployment
   - Secure the contract owner's private keys using hardware wallets or multi-sig
   - Test all functionality thoroughly on testnet before mainnet deployment

### Limitations

- Token URIs are not currently implemented (returns `none`)
- Quality test results are overwritten if recorded multiple times for the same token
- No built-in mechanism for contract upgrades or migrations
- Authorization changes take effect immediately without time locks

## Use Cases

### Manufacturing Chain Tracking
Track fiber optic cables from production through installation, maintaining a complete chain of custody.

### Quality Assurance Programs
Create verifiable quality records that cannot be altered, ensuring accountability and compliance.

### Supply Chain Transparency
Enable customers and installers to verify cable authenticity and quality certification before deployment.

### Regulatory Compliance
Maintain immutable records for regulatory audits and certification requirements.

### Insurance and Warranty
Provide verifiable proof of manufacturing quality and testing for insurance claims and warranty validation.

## Contributing

Contributions are welcome! Please ensure:

- All tests pass before submitting pull requests
- Code follows Clarity best practices
- New features include comprehensive tests
- Documentation is updated accordingly

## License

[Specify your license here]

## Support

For issues, questions, or contributions, please [specify contact method or repository issue tracker].

## Acknowledgments

Built with Clarinet and the Stacks blockchain ecosystem.
