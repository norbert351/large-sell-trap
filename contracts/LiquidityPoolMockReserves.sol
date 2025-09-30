// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

/// @title LiquidityPoolMockReserves
/// @notice A very simple mock of an LP that tracks reserves and simulates swaps.
///         Designed for testing the LargeSellTrap logic (not production-safe!).
contract LiquidityPoolMockReserves {
    uint112 private reserve0;
    uint112 private reserve1;
    uint32 private lastTimestamp;

    bool public cooldown; // toggled by ResponseContract

    event Swap(uint256 amountIn, uint8 tokenOut, uint112 newR0, uint112 newR1);
    event CooldownUpdated(bool active);

    constructor(uint112 _r0, uint112 _r1) {
        reserve0 = _r0;
        reserve1 = _r1;
        lastTimestamp = uint32(block.timestamp);
        cooldown = false;
    }

    /// @notice Standard UniswapV2-like reserves getter
    function getReserves() external view returns (uint112, uint112, uint32) {
        return (reserve0, reserve1, lastTimestamp);
    }

    /// @notice Simulate a swap: user sells one token into the pool.
    /// @param amountIn how much of one side to sell
    /// @param tokenOut 0 = sell token0 for token1, 1 = sell token1 for token0
    function swap(uint112 amountIn, uint8 tokenOut) external {
        require(amountIn > 0, "invalid amount");
        require(tokenOut == 0 || tokenOut == 1, "bad tokenOut");

        if (tokenOut == 0) {
            // simulate selling token1 into the pool (reduces reserve1)
            require(reserve1 > amountIn, "not enough reserve1");
            reserve1 -= amountIn;
            reserve0 += amountIn; // naive add to other side
        } else {
            // simulate selling token0 into the pool (reduces reserve0)
            require(reserve0 > amountIn, "not enough reserve0");
            reserve0 -= amountIn;
            reserve1 += amountIn;
        }

        lastTimestamp = uint32(block.timestamp);
        emit Swap(amountIn, tokenOut, reserve0, reserve1);
    }

    /// @notice Enable or disable cooldown (called by ResponseContract)
    function setCooldown(bool on) external {
        cooldown = on;
        emit CooldownUpdated(on);
    }
}
