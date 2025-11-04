# Budget Spreadsheet Adventure

**Transforms monthly budgets into open-world pivot quests.**

## Overview

Budget Spreadsheet Adventure is a blockchain-based financial management system built on the Stacks blockchain using Clarity smart contracts. This innovative platform gamifies budget tracking by transforming mundane financial data into an engaging, quest-like experience where receipts and forecasts become interactive elements of your financial journey.

## Core Concepts

The system leverages two specialized smart contracts that work independently to manage different aspects of budget tracking:

### 1. Receipt OCR Gremlin
A smart contract that processes and categorizes financial receipts on-chain. True to its mischievous nature, it brings an element of unpredictability to expense categorization, particularly favoring "infrastructure" classifications for coffee purchases and other developer essentials.

### 2. Forecast Fantasy League
A forward-looking contract that manages budget forecasts and projections. It operates like a fantasy league where users draft line items and track their materialization over time, creating a competitive and engaging approach to financial planning.

## Features

- **Decentralized Budget Management**: Store and manage budget data on the Stacks blockchain
- **Transparent Categorization**: All expense categorizations are recorded immutably on-chain
- **Forecast Tracking**: Create and monitor budget projections with built-in accountability
- **Simple Architecture**: Clean, straightforward smart contract implementation without cross-contract dependencies
- **Developer-Friendly**: Built with Clarity for security and predictability

## Technical Architecture

### Smart Contracts

The project consists of two independent Clarity smart contracts:

- `receipt-ocr-gremlin.clar` - Handles receipt processing and categorization
- `forecast-fantasy-league.clar` - Manages budget forecasts and line item tracking

### Design Principles

- **No Cross-Contract Calls**: Each contract operates independently for maximum simplicity and security
- **No Trait Usage**: Straightforward implementation without complex trait systems
- **Clarity-Native**: Built entirely with Clarity's native data types and functions
- **Immutable Records**: All financial data is permanently recorded on-chain

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- Node.js (for testing framework)
- Git

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Budget-Spreadsheet-Adventure
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
npm test
```

### Development

The project follows a structured development workflow:

- **main branch**: Contains project initialization files and documentation
- **development branch**: Active development branch where contracts are created and modified

## Project Structure

```
Budget-Spreadsheet-Adventure/
├── contracts/
│   ├── receipt-ocr-gremlin.clar
│   └── forecast-fantasy-league.clar
├── tests/
│   ├── receipt-ocr-gremlin.test.ts
│   └── forecast-fantasy-league.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Usage

### Receipt OCR Gremlin

The Receipt OCR Gremlin contract allows you to:
- Submit receipts with vendor and amount information
- Automatically categorize expenses (with a bias toward "infrastructure")
- Query historical receipts by category
- Track spending patterns over time

### Forecast Fantasy League

The Forecast Fantasy League contract enables:
- Creating budget forecast entries
- Drafting line items for upcoming expenses
- Tracking which forecasted items materialize
- Comparing projections against actuals

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Testing

Run the test suite:

```bash
clarinet test
```

Or using the npm script:

```bash
npm test
```

## License

This project is open source and available for educational and experimental purposes.

## Disclaimer

This is an experimental project for learning and demonstration purposes. Do not use for managing real financial data without proper security audits and testing.

## Support

For issues, questions, or contributions, please open an issue on the GitHub repository.

---

**Built with Clarity on Stacks** 🔥
