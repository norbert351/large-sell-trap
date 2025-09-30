// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

interface ILPReserves {
    function getReserves() external view returns (uint112, uint112, uint32);
}

contract LargeSellTrap {
    address public owner;
    address public pool; // monitored LP
    uint256 public thresholdBp; // e.g. 2000 = 20%

    event Checked(uint112 r0, uint112 r1, uint256 at);
    event Triggered(uint256 dropBp, string reason, uint256 at);
    event ThresholdUpdated(uint256 newBp, uint256 at);

    constructor(address _pool, uint256 _thresholdBp) {
        require(_pool != address(0), "invalid pool");
        require(_thresholdBp > 0 && _thresholdBp <= 10000, "invalid threshold");
        owner = msg.sender;
        pool = _pool;
        thresholdBp = _thresholdBp;
    }

    modifier onlyOwner() {
        _onlyOwner();
        _;
    }

    function _onlyOwner() internal view {
        require(msg.sender == owner, "only owner");
    }

    /// @notice Decide if cooldown should be triggered based on current reserves.
    /// We look at how much the *smaller side* has dropped relative to total liquidity.
    function shouldRespond()
        external
        view
        returns (bool triggered, string memory reason, uint256 dropBp)
    {
        (uint112 r0, uint112 r1, ) = ILPReserves(pool).getReserves();
        uint256 total = uint256(r0) + uint256(r1);
        if (total == 0) {
            return (false, "empty pool", 0);
        }

        // Compute the % share of the smaller reserve
        uint256 minReserve = r0 < r1 ? r0 : r1;
        uint256 minBp = (minReserve * 10000) / total;

        // dropBp = "how much liquidity has been drained from the small side"
        dropBp = 10000 - (minBp * 2); // because balanced pool ≈ 50/50

        if (dropBp >= thresholdBp) {
            return (true, "large sell detected", dropBp);
        }
        return (false, "within safe bounds", dropBp);
    }

    function setThreshold(uint256 bp) external onlyOwner {
        require(bp > 0 && bp <= 10000, "bad threshold");
        thresholdBp = bp;
        emit ThresholdUpdated(bp, block.timestamp);
    }

    function collect() external returns (uint112 r0, uint112 r1, uint256 ts) {
        (r0, r1, ) = ILPReserves(pool).getReserves();
        ts = block.timestamp;
        emit Checked(r0, r1, ts);
    }
}
