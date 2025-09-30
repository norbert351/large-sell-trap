# Large-Sell Trap — Quick Start

This project contains a Large-Sell Throttle (LP protector) trap implemented in Solidity with Foundry tests.

## Files
- contracts/LargeSellTrap.sol
- contracts/LiquidityPoolMockReserves.sol
- contracts/ResponseContract.sol
- test/LargeSellTrap.t.sol
- foundry.toml
- drosera.toml

## Requirements
- Foundry (forge)

## Setup
1. Install foundry: https://book.getfoundry.sh/ (foundryup)
2. In project root run:
   - `forge install foundry-rs/forge-std --no-commit` (to get forge-std in lib/)
   - `forge build`
   - `forge test -vv`

## What it does
- `LargeSellTrap` monitors a pool's reserves and signals when a single swap removes more than `thresholdBp` basis points of liquidity.
- `ResponseContract` can set cooldown on the mock pool to block further swaps.

## Notes
This is a demo/test project. For production, integrate with actual Uniswap-like pools, add access control (multisig/time-lock), and audit carefully.
