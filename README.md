
Debatix is a decentralized platform that rewards intellectual contributions through tokenized debate clubs. Users can create debate topics, participate in discussions, vote on arguments, and earn tokens for quality contributions to intellectual discourse.

## Key Features

### 🎯 Core Functionality
- **Debate Creation**: Users can create new debate topics with configurable parameters
- **Participation System**: Members can join debates and submit arguments
- **Token Rewards**: Earn DEBATE tokens for creating topics, participating, and receiving votes
- **Voting Mechanism**: Community-driven voting on argument quality
- **Reputation System**: Track user contributions and debate history

### 💰 Token Economics
- **DEBATE Token**: Native token for rewarding contributions
- **Reward Distribution**: Automatic token distribution based on participation and votes
- **Staking Mechanism**: Users must stake tokens to create debates (anti-spam measure)
- **Vote Incentives**: Voters earn small rewards for participating in the democratic process

### 🏛️ Governance Features
- **Debate Moderation**: Community-driven content moderation
- **Parameter Adjustment**: Configurable reward amounts and debate settings
- **Reputation Tracking**: Long-term contributor recognition system

## Smart Contract Architecture

The Debatix system consists of a single comprehensive smart contract that handles:

1. **User Management**: Registration and profile management
2. **Token Operations**: Minting, transfers, and reward distribution
3. **Debate Lifecycle**: Creation, participation, and resolution
4. **Voting System**: Argument scoring and democratic participation
5. **Reward Distribution**: Automated token rewards for quality contributions

## Technical Specifications

- **Platform**: Stacks Blockchain
- **Language**: Clarity
- **Token Standard**: SIP-010 Compatible
- **Architecture**: Single contract design for simplicity
- **Security**: Built-in anti-spam and moderation mechanisms

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for testing
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository
2. Navigate to the project directory
3. Run `clarinet check` to validate contracts
4. Deploy to your preferred network

### Usage

1. **Register**: Create your Debatix profile
2. **Stake**: Deposit tokens to create debates
3. **Participate**: Join debates by submitting arguments
4. **Vote**: Evaluate and vote on community arguments
5. **Earn**: Collect tokens based on your contributions

## Contract Functions

### Public Functions
- `register-user()`: Register as a Debatix participant
- `create-debate()`: Start a new debate topic
- `join-debate()`: Participate in existing debates
- `submit-argument()`: Add your perspective to debates
- `vote-on-argument()`: Vote on argument quality
- `claim-rewards()`: Collect earned tokens

### Read-Only Functions
- `get-debate-info()`: Retrieve debate details
- `get-user-stats()`: View user reputation and stats
- `get-argument-details()`: Check argument information
- `get-token-balance()`: View DEBATE token balance

## Reward Structure

- **Debate Creation**: 50 DEBATE tokens
- **Argument Submission**: 25 DEBATE tokens
- **Receiving Upvote**: 10 DEBATE tokens per vote
- **Voting Participation**: 5 DEBATE tokens per vote cast
- **Quality Bonuses**: Additional rewards for highly-voted content

## Security Features

- **Spam Prevention**: Token staking requirements for debate creation
- **Vote Manipulation Protection**: One vote per user per argument
- **Reward Caps**: Maximum daily token earning limits
- **Content Moderation**: Community-driven flagging system

## Development

### Testing
Run `clarinet test` to execute the test suite covering all major functionality.

### Deployment
Use `clarinet deploy` to deploy contracts to your target network.

## Contributing

We welcome contributions to the Debatix ecosystem! Please review our contribution guidelines and submit pull requests for improvements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or feature requests, please open an issue on our GitHub repository or join our community discussions.

---

**Built with ❤️ for intellectual discourse and decentralized governance**