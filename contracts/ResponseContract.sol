// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {LiquidityPoolMockReserves} from "./LiquidityPoolMockReserves.sol";

contract ResponseContract {
    address public admin;

    event Executed(address indexed who, address pool, bool cooldown, uint256 at);
    event AdminTransferred(address indexed previous, address indexed next);

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        _onlyAdmin();
        _;
    }
    function _onlyAdmin() internal view {
        require(msg.sender == admin, "only admin");
    }

    /// @notice enable/disable cooldown on the target pool
    function execute(address pool, bool flag) external onlyAdmin {
        LiquidityPoolMockReserves(pool).setCooldown(flag);
        emit Executed(msg.sender, pool, flag, block.timestamp);
    }

    function transferAdmin(address newAdmin) external onlyAdmin {
        require(newAdmin != address(0), "invalid admin");
        address prev = admin;
        admin = newAdmin;
        emit AdminTransferred(prev, newAdmin);
    }
}
