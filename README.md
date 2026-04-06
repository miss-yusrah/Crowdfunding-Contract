# Crowdfunding Smart Contracts

A Foundry-based smart contract project implementing upgradeable crowdfunding contracts using UUPS proxy pattern.

## Overview

This project contains two versions of a crowdfunding contract:

### CrowdfundingV1

Core crowdfunding functionality with the following features:

- Set funding goal and deadline
- Accept contributions from donors
- Withdraw funds if goal is reached after deadline
- Refund contributions if goal is not reached
- Reentrancy protection

### CrowdfundingV2

Enhanced version with additional features:

- Extend the deadline (owner only)
- Enhanced refund claiming with tracking
- Version identifier
- Backward compatible with V1

## Architecture

Both contracts use the UUPS (Universal Upgradeable Proxy Standard) pattern with:

- `Initializable` for initialization logic
- `OwnableUpgradeable` for access control
- `UUPSUpgradeable` for upgrade authorization

## Project Structure

```solidity
src/
  ├── CrowdfundingV1.sol    # Base crowdfunding contract
  └── CrowdfundingV2.sol    # Enhanced version with new features

test/
  ├── CrowdfundingV1.t.sol  # V1 tests (6 tests)
  └── CrowdfundingV2.t.sol  # V2 tests (5 tests)
```

## Getting Started

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- Node.js (for upgrade safety validation)

### Build

```bash
forge build
```

### Test

```bash
forge test
```

## Key Contracts

### CrowdfundingV1

| Function                           | Description                                   |
| ---------------------------------- | --------------------------------------------- |
| `initialize(address, uint256, uint256)` | Initialize with owner, goal, and deadline |
| `contribute()`                     | Accept ETH contributions                      |
| `withdraw()`                       | Owner withdraws funds if goal reached         |
| `refund()`                         | Contributor claims refund if goal not reached |

### CrowdfundingV2

| Function                      | Description                          |
| ----------------------------- | ------------------------------------ |
| `extendDeadline(uint256)`     | Owner extends the deadline           |
| `claimRefund()`               | Contributor claims refund with tracking |
| `getClaimedRefund(address)`   | View claimed refund amount           |
| `version()`                   | Returns contract version (2)         |



## Security Notes

- Reentrancy guard implemented in withdraw and refund functions
- Owner-only functions protected with `onlyOwner` modifier
- Proxy initialization disabled in constructor to prevent misuse
- Uses OpenZeppelin's battle-tested implementations
