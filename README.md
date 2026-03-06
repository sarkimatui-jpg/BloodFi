## Overview

BloodFi is a blockchain-based platform that incentivizes blood donation by rewarding verified donors with BFI tokens. The system creates a transparent and secure way to track donations, verify donor eligibility, and distribute rewards to encourage regular blood donation.

## Features

### Core Functionality
- **Token Rewards**: Donors receive BFI tokens for verified donations
- **Donor Verification**: Medical professionals can verify donation records
- **Eligibility Tracking**: System tracks donor eligibility periods and restrictions
- **Reward Calculation**: Dynamic reward amounts based on donation frequency and blood type rarity
- **Admin Controls**: Comprehensive management tools for system administrators

### Smart Contract Features
- **SIP-010 Compatible**: Full fungible token standard implementation
- **Access Control**: Role-based permissions for verifiers and administrators
- **Donation History**: Complete on-chain record of all donations
- **Cooldown Periods**: Enforced waiting periods between donations
- **Emergency Controls**: Admin functions for pausing and resuming operations

## Technical Architecture

### Contract Structure
- `blood-donation-token.clar` - Main contract handling all BloodFi functionality
- Implements SIP-010 fungible token standard
- Uses principal-based access control
- Stores donation records and donor profiles

### Key Data Structures
- **Donor Profiles**: Tracks donation history, eligibility, and rewards
- **Donation Records**: Immutable records of each verified donation
- **Verifier Registry**: Authorized medical professionals who can verify donations
- **Token Balances**: Standard SIP-010 balance tracking

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm for testing
- Basic understanding of Clarity smart contracts

### Installation
1. Clone the repository
2. Navigate to the project directory
3. Install dependencies:
   ```bash
   npm install
   ```

### Development
- Check contract syntax: `clarinet check`
- Run tests: `npm test`
- Deploy locally: `clarinet integrate`

## Contract Functions

### Public Functions
- `transfer` - Transfer BFI tokens between accounts
- `register-donor` - Register as a blood donor
- `record-donation` - Verify and record a blood donation
- `claim-rewards` - Claim accumulated reward tokens
- `get-donation-history` - View donor's complete donation history

### Admin Functions
- `add-verifier` - Authorize medical professionals
- `remove-verifier` - Remove verifier permissions
- `set-reward-rate` - Update token reward amounts
- `pause-contract` - Emergency pause functionality
- `resume-contract` - Resume contract operations

### Read-Only Functions
- `get-balance` - Check token balance
- `get-donor-info` - Retrieve donor profile information
- `get-total-donations` - Get total platform donations
- `is-eligible-donor` - Check donor eligibility status

## Token Economics

### Reward Structure
- **First-time donors**: 100 BFI tokens
- **Regular donors**: 50 BFI tokens per donation
- **Rare blood types**: Additional 25 BFI token bonus
- **Milestone rewards**: Extra tokens for donation milestones (10th, 25th, 50th donations)

### Supply Management
- Initial token supply: 1,000,000 BFI
- Reward pool managed by contract admin
- Emergency mint function for additional rewards if needed

## Security Features

### Access Control
- Only authorized verifiers can record donations
- Admin-only functions protected by principal verification
- Multi-level permission system

### Data Integrity
- Immutable donation records
- Cryptographic verification of all transactions
- Comprehensive event logging

### Safety Measures
- Cooldown periods prevent donation abuse
- Emergency pause functionality
- Rate limiting on reward claims

## Testing

The project includes comprehensive tests covering:
- Token transfer functionality
- Donation recording and verification
- Access control mechanisms
- Edge cases and error conditions
- Integration testing

Run tests with:
```bash
npm test
```

## Deployment

### Local Development
1. Start Clarinet console: `clarinet console`
2. Deploy contracts: `::deploy_contracts`
3. Interact with functions via console

### Testnet Deployment
1. Configure testnet settings in `settings/Testnet.toml`
2. Deploy using: `clarinet deployments generate --testnet`
3. Apply deployment plan

### Mainnet Deployment
1. Configure mainnet settings in `settings/Mainnet.toml`
2. Generate deployment plan: `clarinet deployments generate --mainnet`
3. Review and apply deployment

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## Roadmap

### Phase 1 (Current)
- ✅ Core token functionality
- ✅ Donor registration and verification
- ✅ Basic reward distribution

### Phase 2 (Planned)
- 🔄 Integration with blood bank APIs
- 🔄 Mobile application interface
- 🔄 Enhanced analytics dashboard

### Phase 3 (Future)
- 📋 Cross-chain compatibility
- 📋 NFT certificates for donors
- 📋 Partnership integrations

## License

MIT License - see LICENSE file for details

## Support

For questions and support:
- Create an issue in the GitHub repository
- Join our Discord community
- Email: support@bloodfi.org

---

**Disclaimer**: This system is designed to complement, not replace, existing blood donation verification processes. Always follow official medical guidelines and blood bank procedures.