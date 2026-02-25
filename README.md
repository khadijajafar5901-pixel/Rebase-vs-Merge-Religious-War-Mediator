# Rebase vs Merge Religious War Mediator

A Clarity smart contract system that brings peace and transparency to the eternal debate between git rebase and merge workflows.

## Overview

The **Rebase vs Merge Religious War Mediator** is a blockchain-based system designed to track, analyze, and mediate the ongoing battles between different git workflow philosophies. This project implements two core contracts that help development teams find common ground while maintaining historical records of their git practices.

## Problem Statement

Software development teams often face heated debates about git workflows:
- **Merge advocates** value preserving complete history
- **Rebase purists** prefer clean, linear commit graphs
- Teams waste hours debating instead of shipping features
- Messy merge commits like "Merge branch main into main" proliferate
- Interactive rebase anxiety peaks before important demos

This system provides transparent tracking and analytics to help teams make data-driven decisions about their git workflows.

## Smart Contracts

### 1. merge-commit-shame-detector
Identifies and tracks those embarrassing "Merge branch main into main" commits that result from panicked merging sessions. Helps teams recognize patterns and improve their merge hygiene.

**Key Features:**
- Track merge commit occurrences by developer
- Calculate shame scores based on merge patterns
- Store historical data on-chain for transparency
- Generate insights for team retrospectives

### 2. interactive-rebase-anxiety-monitor
Monitors the stress levels during interactive rebase operations, especially before critical demos. Provides metrics to help teams understand the cognitive load of different git workflows.

**Key Features:**
- Record anxiety levels during rebase operations
- Track time spent in interactive rebase sessions
- Correlate demo proximity with anxiety spikes
- Support team mental health awareness

## Project Structure

```
Rebase-vs-Merge-Religious-War-Mediator/
├── contracts/
│   ├── merge-commit-shame-detector.clar
│   └── interactive-rebase-anxiety-monitor.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites

- [Clarinet](https://docs.hiro.so/clarinet) installed
- Basic understanding of Clarity smart contracts
- A sense of humor about git workflows

### Installation

1. Clone the repository:
```bash
git clone https://github.com/khadijajafar5901-pixel/Rebase-vs-Merge-Religious-War-Mediator.git
cd Rebase-vs-Merge-Religious-War-Mediator
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
clarinet test
```

### Development

Create new contracts:
```bash
clarinet contract new <contract-name>
```

Test contracts locally:
```bash
clarinet console
```

## Contract Architecture

Both contracts follow these principles:
- **No cross-contract calls** - Each contract operates independently
- **Pure Clarity** - No external dependencies or trait usage
- **Data integrity** - Immutable blockchain storage for git workflow analytics
- **Simple interfaces** - Easy-to-use public functions

## Use Cases

1. **Team Retrospectives**: Use on-chain data to discuss git workflow effectiveness
2. **Onboarding**: Help new developers understand team git practices
3. **Process Improvement**: Identify patterns that indicate workflow problems
4. **Mental Health**: Recognize when git complexity is causing team stress

## Contributing

Contributions welcome! Whether you're team rebase or team merge, we accept all PRs (after proper review, of course).

## License

MIT License - Because even git workflow mediators should be free and open.

## Acknowledgments

Inspired by countless hours of git workflow debates and the universal developer experience of merge conflicts at 4:59 PM on Friday.

---

*"In git we trust, but first we track."*
