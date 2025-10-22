# CircLoop

A blockchain-based circular economy tracking system for waste valorization, recycling innovation, and resource recovery. Built on the Stacks blockchain using Clarity smart contracts.

## Description

CircLoop is a decentralized platform that incentivizes sustainable waste management practices through tokenized rewards. The system tracks waste materials from registration through valorization and recovery, while enabling participants to submit and share recycling innovations. By creating an immutable record of circular economy activities, CircLoop promotes transparency, accountability, and environmental stewardship.

## Features

- **Waste Material Registry**: Register and track waste materials with detailed metadata including type, quantity, location, and status
- **Valorization Tracking**: Record waste transformation events with efficiency metrics and output tracking
- **Recycling Innovation Hub**: Submit and share innovative recycling methods with impact scoring
- **Resource Recovery Events**: Document recovery activities with environmental impact measurements
- **Token Reward System**: Automatic token rewards for participation in circular economy activities
- **User Statistics**: Comprehensive tracking of user contributions and earned rewards
- **Verification System**: Owner-controlled verification for valorization records and innovation approvals
- **Status Management**: Material owners can update waste material status throughout the lifecycle

## Technical Specifications

### Blockchain Platform
- **Network**: Stacks Blockchain
- **Language**: Clarity v2
- **Epoch**: 2.5

### Smart Contract Details

**Contract Name**: CircLoop

**Data Structures**:
- Waste Materials: Tracks registered waste with status lifecycle (available, processing, valorized)
- Valorization Records: Documents waste transformation events with efficiency metrics
- Innovation Records: Stores recycling innovations with approval workflow
- Recovery Events: Records resource recovery activities with environmental impact
- User Statistics: Aggregates user participation and rewards
- Token Balances: Manages internal reward token distribution

**Reward Rates** (in micro-tokens):
- Valorization: 100 micro-tokens per event
- Innovation Submission: 500 micro-tokens per submission
- Recovery Event: 200 micro-tokens per event

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-found | Requested resource does not exist |
| u102 | err-already-exists | Resource already registered |
| u103 | err-invalid-amount | Invalid quantity or score value |
| u104 | err-unauthorized | User lacks permission for action |
| u105 | err-invalid-status | Invalid status value |

## Installation

### Prerequisites

- Node.js (v14 or higher)
- Clarinet CLI tool
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CircLoop
```

2. Navigate to the contract directory:
```bash
cd CircLoop_contract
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

### Register Waste Material

Register a new waste material in the system:

```clarity
(contract-call? .CircLoop register-material
    "plastic-bottles"
    u500
    "kg"
    "Warehouse A, District 5")
```

**Parameters**:
- `material-type`: Type of waste material (string, max 50 chars)
- `quantity`: Amount of material (uint, must be > 0)
- `unit`: Measurement unit (string, max 20 chars)
- `location`: Physical location (string, max 100 chars)

**Returns**: Material ID (uint)

### Record Valorization Event

Document a waste transformation:

```clarity
(contract-call? .CircLoop record-valorization
    u0
    u500
    u450
    "recycled-plastic-pellets"
    u90)
```

**Parameters**:
- `material-id`: ID of the waste material being processed
- `input-quantity`: Amount of input material
- `output-quantity`: Amount of output produced
- `output-type`: Type of output material (string, max 50 chars)
- `efficiency-rate`: Processing efficiency percentage (0-100)

**Returns**: Valorization ID (uint)
**Reward**: 100 micro-tokens

### Submit Innovation

Share a recycling innovation:

```clarity
(contract-call? .CircLoop submit-innovation
    "Chemical Recycling for Mixed Plastics"
    "Novel pyrolysis process that converts mixed plastic waste into high-quality fuel and chemical feedstock with 85% efficiency"
    "mixed-plastics,HDPE,LDPE,PP"
    u85)
```

**Parameters**:
- `innovation-name`: Name of the innovation (string, max 100 chars)
- `description`: Detailed description (string, max 500 chars)
- `material-types`: Applicable material types (string, max 200 chars)
- `impact-score`: Impact rating 0-100

**Returns**: Innovation ID (uint)
**Reward**: 500 micro-tokens

### Record Recovery Event

Log a resource recovery activity:

```clarity
(contract-call? .CircLoop record-recovery
    u0
    u450
    "mechanical-separation"
    "Recycling Plant B"
    u2250)
```

**Parameters**:
- `material-id`: ID of the material being recovered
- `recovered-quantity`: Amount recovered
- `recovery-method`: Method used (string, max 100 chars)
- `destination`: Destination location (string, max 100 chars)
- `environmental-impact`: CO2 saved in kg

**Returns**: Recovery ID (uint)
**Reward**: 200 micro-tokens

### Query Functions

**Get Material Information**:
```clarity
(contract-call? .CircLoop get-material u0)
```

**Get User Statistics**:
```clarity
(contract-call? .CircLoop get-user-stats 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Get Token Balance**:
```clarity
(contract-call? .CircLoop get-token-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

**Get Reward Rates**:
```clarity
(contract-call? .CircLoop get-reward-rates)
```

**Get Total Counts**:
```clarity
(contract-call? .CircLoop get-material-count)
(contract-call? .CircLoop get-valorization-count)
(contract-call? .CircLoop get-innovation-count)
(contract-call? .CircLoop get-recovery-count)
```

## Contract Functions Documentation

### Public Functions

#### Material Management

**register-material**
- Registers new waste material in the system
- Automatically assigns unique material ID
- Updates user statistics
- Returns: `(ok material-id)` or error

**update-material-status**
- Updates the status of a registered material
- Only callable by material owner
- Valid statuses: "available", "processing", "valorized"
- Returns: `(ok true)` or error

#### Valorization

**record-valorization**
- Records waste transformation event
- Updates material status to "valorized"
- Mints reward tokens to processor
- Updates user statistics
- Returns: `(ok valorization-id)` or error

**verify-valorization**
- Verifies a valorization record (owner only)
- Marks record as verified
- Returns: `(ok true)` or error

#### Innovation

**submit-innovation**
- Submits a new recycling innovation
- Mints reward tokens to innovator
- Updates user statistics
- Returns: `(ok innovation-id)` or error

**approve-innovation**
- Approves an innovation submission (owner only)
- Marks innovation as approved
- Returns: `(ok true)` or error

#### Recovery

**record-recovery**
- Records resource recovery event
- Tracks environmental impact (CO2 savings)
- Mints reward tokens to recoverer
- Updates user statistics
- Returns: `(ok recovery-id)` or error

#### Admin Functions

**set-valorization-reward**
- Updates reward rate for valorization events (owner only)
- Parameter: `new-reward` (uint)
- Returns: `(ok true)` or error

**set-innovation-reward**
- Updates reward rate for innovation submissions (owner only)
- Parameter: `new-reward` (uint)
- Returns: `(ok true)` or error

**set-recovery-reward**
- Updates reward rate for recovery events (owner only)
- Parameter: `new-reward` (uint)
- Returns: `(ok true)` or error

### Read-Only Functions

**get-material**
- Retrieves material information by ID
- Parameter: `material-id` (uint)
- Returns: Material data or none

**get-valorization**
- Retrieves valorization record by ID
- Parameter: `valorization-id` (uint)
- Returns: Valorization data or none

**get-innovation**
- Retrieves innovation record by ID
- Parameter: `innovation-id` (uint)
- Returns: Innovation data or none

**get-recovery**
- Retrieves recovery event by ID
- Parameter: `recovery-id` (uint)
- Returns: Recovery data or none

**get-user-stats**
- Retrieves user statistics
- Parameter: `user` (principal)
- Returns: User stats or none

**get-token-balance**
- Retrieves token balance for an address
- Parameter: `owner` (principal)
- Returns: Balance (uint)

**get-material-count**
- Returns total number of registered materials
- Returns: Count (uint)

**get-valorization-count**
- Returns total number of valorization records
- Returns: Count (uint)

**get-innovation-count**
- Returns total number of innovation submissions
- Returns: Count (uint)

**get-recovery-count**
- Returns total number of recovery events
- Returns: Count (uint)

**get-contract-owner**
- Returns the contract owner address
- Returns: Principal

**get-reward-rates**
- Returns current reward rates for all activities
- Returns: Tuple with valorization, innovation, and recovery rates

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .CircLoop get-contract-owner)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Ensure thorough testing on testnet

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Document deployed contract address

## Security Notes

### Access Control
- Contract owner privileges are set at deployment and cannot be transferred
- Material status updates are restricted to the material owner
- Verification and approval functions are owner-only operations
- No functions allow unauthorized token transfers or balance manipulation

### Input Validation
- All quantity and amount inputs are validated to be greater than zero
- Efficiency rates and impact scores are constrained to 0-100 range
- String inputs have defined maximum lengths to prevent overflow
- Material existence is verified before recording valorization or recovery events

### Best Practices
- Review all transaction parameters before submission
- Verify material IDs exist before processing operations
- Monitor reward rates for economic sustainability
- Implement off-chain verification processes for critical operations
- Regular audits of valorization and innovation records recommended

### Known Limitations
- Reward tokens are internal to the contract (not transferable between users)
- No built-in mechanism for token redemption or exchange
- Material quantities are not automatically decremented during processing
- No time-based constraints on material status transitions
- Innovation impact scores are self-reported without automated verification

### Recommendations
- Implement complementary off-chain systems for:
  - Physical verification of waste materials
  - Independent assessment of innovation impact scores
  - Environmental impact validation
  - Token redemption mechanisms
- Consider implementing role-based access control for larger deployments
- Add events/logging for better transaction tracking and auditing
- Develop governance mechanisms for reward rate adjustments

## License

Please refer to the LICENSE file in the repository for licensing information.

## Contributing

Contributions are welcome. Please submit pull requests or open issues for bugs and feature requests.

## Support

For questions and support, please open an issue in the repository.
