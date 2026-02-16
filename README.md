# CircularFlow

A smart contract system for tracking material flows, waste streams, and valorization in circular economy systems. Built on the Stacks blockchain using Clarity, CircularFlow enables registration of materials, tracking transformations, and incentivizing regenerative practices.

## Overview

CircularFlow provides blockchain-based primitives for implementing circular economy systems that transform waste into valuable resources. The contract tracks the complete lifecycle of materials from waste generation through processing, valorization, and regeneration, while maintaining transparent records and incentivizing sustainable practices.

## Features

- **Material Registry**: Track waste materials and their journey through the circular economy system
- **Participant Management**: Register and manage entities in the circular economy ecosystem
- **Transformation Tracking**: Record waste-to-value transformations with energy and carbon metrics
- **Ownership History**: Maintain complete provenance and transfer history for materials
- **Valorization Rewards**: Incentivize participants for circular economy practices
- **Carbon Accounting**: Track carbon offsets and environmental impact
- **Multi-Category Support**: Handle six material categories (organic, plastic, metal, textile, electronic, construction)
- **Status Workflow**: Monitor materials through four lifecycle stages (waste, processing, valorized, regenerated)

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity 3
- **Contract Version**: 1.0.0
- **Epoch**: Latest

### Material Categories

| Category | ID | Description |
|----------|-----|-------------|
| Organic | 1 | Biodegradable and compostable materials |
| Plastic | 2 | Polymer-based materials |
| Metal | 3 | Ferrous and non-ferrous metals |
| Textile | 4 | Fabric and fiber-based materials |
| Electronic | 5 | Electronic waste and components |
| Construction | 6 | Building and construction materials |

### Material Status States

| Status | ID | Description |
|--------|-----|-------------|
| Waste | 1 | Initial waste state |
| Processing | 2 | Currently being transformed |
| Valorized | 3 | Converted to valuable material |
| Regenerated | 4 | Fully regenerated for reuse |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development tool
- [Stacks CLI](https://docs.stacks.co/references/stacks-cli) - For deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CircularFlow
```

2. Navigate to the contract directory:
```bash
cd CircularFlow_contract
```

3. Verify contract syntax:
```bash
clarinet check
```

4. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Registering as a Participant

```clarity
(contract-call? .CircularFlow register-participant
    "EcoProcessor Inc"
    "Processor")
```

### Registering a Material/Waste Stream

```clarity
(contract-call? .CircularFlow register-material
    u2                              ;; category: plastic
    "Mixed plastic waste from municipal collection"
    u1500                           ;; weight-kg: 1500 kg
    "San Francisco, CA")            ;; origin-location
```

### Recording a Transformation

```clarity
(contract-call? .CircularFlow record-transformation
    u1                              ;; input-material-id
    u2                              ;; output-material-id
    "Plastic to fuel pyrolysis"     ;; transformation-type
    u250                            ;; energy-used-kwh
    u800)                           ;; carbon-offset-kg
```

### Transferring Material Ownership

```clarity
(contract-call? .CircularFlow transfer-material
    u1                              ;; material-id
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)  ;; new-owner
```

### Updating Material Status

```clarity
(contract-call? .CircularFlow update-material-status
    u1                              ;; material-id
    u3)                             ;; new-status: valorized
```

### Querying Material Information

```clarity
(contract-call? .CircularFlow get-material u1)
```

### Checking System Metrics

```clarity
;; Get total waste diverted
(contract-call? .CircularFlow get-total-waste-diverted)

;; Get total materials valorized
(contract-call? .CircularFlow get-total-materials-valorized)

;; Get participant details
(contract-call? .CircularFlow get-participant 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### register-participant
Register a new participant in the circular economy system.

**Parameters:**
- `name` (string-ascii 128): Name of the participant
- `participant-type` (string-ascii 32): Type of participant (e.g., "Collector", "Processor", "Manufacturer")

**Returns:** `(ok true)` on success

**Errors:**
- `err-already-exists (u102)`: Participant already registered

---

#### register-material
Register a new material or waste stream in the system.

**Parameters:**
- `category` (uint): Material category ID (1-6)
- `description` (string-ascii 256): Description of the material
- `weight-kg` (uint): Weight in kilograms
- `origin-location` (string-ascii 128): Location where material originated

**Returns:** `(ok material-id)` - The ID of the newly registered material

**Errors:**
- `err-invalid-amount (u103)`: Weight must be greater than 0
- `err-invalid-category (u106)`: Category must be between 1 and 6

---

#### update-material-status
Update the status of a material in the circular flow.

**Parameters:**
- `material-id` (uint): ID of the material
- `new-status` (uint): New status ID (1-4)

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found (u101)`: Material not found
- `err-unauthorized (u104)`: Caller is not the material owner
- `err-invalid-status (u105)`: Status must be between 1 and 4

---

#### record-transformation
Record a transformation process from waste to valuable material.

**Parameters:**
- `input-material-id` (uint): ID of input material
- `output-material-id` (uint): ID of output material
- `transformation-type` (string-ascii 64): Type of transformation process
- `energy-used-kwh` (uint): Energy consumed in kWh
- `carbon-offset-kg` (uint): Carbon offset in kilograms

**Returns:** `(ok transformation-id)` - The ID of the recorded transformation

**Errors:**
- `err-not-found (u101)`: Input or output material not found
- `err-unauthorized (u104)`: Caller does not own input material

---

#### transfer-material
Transfer ownership of a material to another participant.

**Parameters:**
- `material-id` (uint): ID of the material
- `new-owner` (principal): Address of the new owner

**Returns:** `(ok true)` on success

**Errors:**
- `err-not-found (u101)`: Material not found
- `err-unauthorized (u104)`: Caller is not the current owner

---

#### award-valorization-reward
Award rewards to participants for valorization activities (contract owner only).

**Parameters:**
- `participant` (principal): Address of the participant
- `reward-amount` (uint): Amount of rewards to award
- `carbon-credits` (uint): Carbon credits to award

**Returns:** `(ok true)` on success

**Errors:**
- `err-owner-only (u100)`: Only contract owner can award rewards

---

### Read-Only Functions

#### get-material
Retrieve material details by ID.

**Parameters:**
- `material-id` (uint): ID of the material

**Returns:** Optional material data structure

---

#### get-transformation
Retrieve transformation details by ID.

**Parameters:**
- `transformation-id` (uint): ID of the transformation

**Returns:** Optional transformation data structure

---

#### get-participant
Retrieve participant details.

**Parameters:**
- `participant` (principal): Address of the participant

**Returns:** Optional participant data structure

---

#### get-rewards
Retrieve valorization rewards for a participant.

**Parameters:**
- `participant` (principal): Address of the participant

**Returns:** Optional rewards data structure

---

#### get-total-waste-diverted
Get the total amount of waste diverted from landfills.

**Returns:** `(ok total-weight)` - Total weight in kilograms

---

#### get-total-materials-valorized
Get the total number of materials that have been valorized.

**Returns:** `(ok count)` - Total count

---

#### get-ownership-history
Retrieve ownership history for a material at a specific sequence.

**Parameters:**
- `material-id` (uint): ID of the material
- `sequence` (uint): Sequence number in history

**Returns:** Optional ownership history entry

## Deployment Guide

### Local Development (Clarinet)

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy the contract in the console:
```clarity
(contract-call? .CircularFlow register-participant "Test User" "Developer")
```

### Testnet Deployment

1. Configure your Stacks testnet account in `Clarinet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Configure mainnet deployment settings:
```bash
clarinet deployments generate --mainnet
```

3. Review the generated deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

## Data Structures

### Material
```clarity
{
    owner: principal,
    category: uint,
    description: (string-ascii 256),
    weight-kg: uint,
    status: uint,
    origin-location: (string-ascii 128),
    created-at: uint,
    updated-at: uint
}
```

### Transformation
```clarity
{
    input-material-id: uint,
    output-material-id: uint,
    processor: principal,
    transformation-type: (string-ascii 64),
    energy-used-kwh: uint,
    carbon-offset-kg: uint,
    timestamp: uint
}
```

### Participant
```clarity
{
    name: (string-ascii 128),
    participant-type: (string-ascii 32),
    materials-processed: uint,
    total-carbon-offset: uint,
    reputation-score: uint,
    registered-at: uint
}
```

### Valorization Rewards
```clarity
{
    total-rewards: uint,
    materials-valorized: uint,
    carbon-credits: uint
}
```

## Security Notes

### Access Control

- **Material Ownership**: Only material owners can update status or transfer ownership
- **Transformation Recording**: Requires ownership of input material and participant registration
- **Reward Distribution**: Restricted to contract owner only
- **Participant Registration**: Self-registration allowed, one account per participant

### Best Practices

1. **Validation**: All inputs are validated for correct ranges and non-zero values
2. **Immutable History**: Ownership history is append-only and cannot be modified
3. **Atomic Operations**: State changes are atomic within transaction boundaries
4. **Error Handling**: Comprehensive error codes for all failure scenarios

### Known Limitations

- **Transfer History**: The `get-material-transfer-count` function currently has limited depth checking
- **Bulk Operations**: No batch processing functions; each operation is individual
- **Status Transitions**: No enforcement of sequential status progression (e.g., waste -> processing -> valorized)
- **Reward Mechanism**: Manual reward distribution by contract owner; no automated incentive calculation

### Audit Recommendations

Before mainnet deployment, consider:
- Third-party security audit
- Extended testnet validation period
- Gas optimization review
- Edge case testing for all state transitions
- Load testing for high-volume scenarios

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | err-owner-only | Operation restricted to contract owner |
| 101 | err-not-found | Requested resource not found |
| 102 | err-already-exists | Resource already exists |
| 103 | err-invalid-amount | Invalid amount (must be > 0) |
| 104 | err-unauthorized | Unauthorized access attempt |
| 105 | err-invalid-status | Invalid status value |
| 106 | err-invalid-category | Invalid category value |

## Use Cases

### Municipal Waste Management
Track waste collection, sorting, and processing through multiple facilities with complete provenance and carbon accounting.

### Industrial Symbiosis
Enable businesses to exchange waste materials as valuable inputs, creating closed-loop supply chains.

### Plastic Recycling Networks
Monitor plastic waste from collection through cleaning, processing, and conversion into new products.

### Construction Material Recovery
Track demolition waste and its transformation into recycled building materials.

### E-Waste Processing
Document the disassembly and recovery of valuable materials from electronic waste.

## Contributing

Contributions are welcome. Please ensure:
- All code follows Clarity best practices
- New functions include comprehensive documentation
- Security implications are considered
- Test coverage is maintained

## License

Please refer to the project license file for licensing information.

## Support

For questions, issues, or contributions, please open an issue in the project repository.
