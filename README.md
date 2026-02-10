
## Overview

This smart contract system enables:

- **Plot Tokenization**: Each garden plot becomes a tradeable digital token
- **Harvest Revenue Sharing**: Automatically split proceeds from harvests among plot owners
- **Plot Management**: Add new plots, update status, and track cultivation details
- **Transparent Distribution**: On-chain record of all harvest sales and profit sharing
- **Community Governance**: Track contributions and participation

## Core Features

### Plot Registration
Garden administrators can register new plots with specific details:
- Plot dimensions and location identifier
- Soil quality rating
- Current cultivation status
- Assigned plot owner

### Harvest Management
Record harvest events and distribute proceeds:
- Log harvest amounts and crop types
- Record sale revenue from harvests
- Automatic proportional distribution to plot token holders
- Historical tracking of all harvest events

### Token Operations
Plot owners can:
- Transfer plot ownership tokens
- View their plot holdings
- Claim accumulated proceeds from harvests
- Check plot cultivation status

### Revenue Distribution
When harvest proceeds are recorded:
- Total revenue is split equally among active plot token holders
- Each holder's share is tracked individually
- Owners can withdraw their accumulated proceeds at any time
- Full transparency of distribution calculations

## Contract Functions

### Administrative Functions
- `register-plot`: Add a new garden plot to the system
- `update-plot-status`: Change the cultivation status of a plot
- `record-harvest`: Log a harvest event and distribute proceeds
- `transfer-admin`: Change contract administrator

### User Functions
- `transfer-plot-token`: Transfer plot ownership to another address
- `claim-proceeds`: Withdraw accumulated harvest proceeds
- `get-plot-details`: View information about a specific plot
- `get-holder-balance`: Check proceeds available for withdrawal

### Read-Only Functions
- `get-total-plots`: Count of registered plots
- `get-total-harvests`: Count of recorded harvest events
- `get-plot-owner`: Find the current owner of a plot
- `get-harvest-details`: View details of a specific harvest event

## Data Structures

### Plot Information
- Plot ID (unique identifier)
- Dimensions (length x width in meters)
- Location identifier
- Soil quality rating (1-10)
- Current owner address
- Cultivation status
- Registration timestamp

### Harvest Records
- Harvest ID (sequential)
- Plot ID where harvest occurred
- Crop type
- Quantity harvested (in kg)
- Sale revenue (in microSTX)
- Distribution timestamp
- Number of recipients

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts

### Installation
```bash
clarinet check
clarinet test
```

### Deployment
Deploy to devnet for testing:
```bash
clarinet integrate
```

## Security Considerations

- Only contract administrator can register plots and record harvests
- Plot ownership transfers require valid token holder authorization
- Proceeds can only be claimed by rightful recipients
- All financial distributions are recorded on-chain

## Use Cases

1. **Community Garden Cooperatives**: Manage shared garden spaces with equitable profit distribution
2. **Urban Agriculture Projects**: Track plot ownership and harvest revenue in city farming initiatives
3. **Educational Gardens**: Demonstrate blockchain applications in agricultural management
4. **Investment Gardens**: Enable fractional ownership of productive garden plots

## Technical Details

- Written in Clarity for Stacks blockchain
- No external contract dependencies
- Gas-optimized for frequent transactions
- Comprehensive error handling

## License

MIT License - Feel free to use and modify for your community garden projects.
