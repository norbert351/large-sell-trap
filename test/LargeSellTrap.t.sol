// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {LargeSellTrap} from "../contracts/LargeSellTrap.sol";
import {LiquidityPoolMockReserves} from "../contracts/LiquidityPoolMockReserves.sol";
import {ResponseContract} from "../contracts/ResponseContract.sol";

contract LargeSellTrapTest is Test {
    LiquidityPoolMockReserves pool;
    LargeSellTrap trap;
    ResponseContract resp;

    address deployer = address(0x1234567890123456789012345678901234567890);

    function setUp() public {
        vm.startPrank(deployer);
        pool = new LiquidityPoolMockReserves(1_000_000 ether, 1_000_000 ether);
        trap = new LargeSellTrap(address(pool), 2000); // 20% threshold
        resp = new ResponseContract();
        vm.stopPrank();
    }

    function test_noTrigger_smallSell() public {
        vm.prank(deployer);
        pool.swap(50_000 ether, 0); // 5% sell

        (bool triggered,,) = trap.shouldRespond();
        assertFalse(triggered, "should not trigger on small sell");
        assertEq(pool.cooldown(), false);
    }

    function test_trigger_largeSell_and_response() public {
        vm.prank(deployer);
        pool.swap(300_000 ether, 0); // 30% sell

        (bool triggered,string memory reason,uint256 bp) = trap.shouldRespond();
        assertTrue(triggered, reason);

        // call response as admin (deployer)
        vm.prank(deployer);
        resp.execute(address(pool), true);

        assertTrue(pool.cooldown(), "cooldown should be active after response");
    }

    function test_reset_and_threshold_update() public {
        vm.prank(deployer);
        pool.swap(400_000 ether, 0); // 40% sell
        (bool triggered,,) = trap.shouldRespond();
        assertTrue(triggered, "should trigger on big sell");

        // enable cooldown via response
        vm.prank(deployer);
        resp.execute(address(pool), true);
        assertTrue(pool.cooldown());

        // reset cooldown by admin (deployer)
        vm.prank(deployer);
        resp.transferAdmin(deployer); // noop but ensures admin flow
        vm.prank(deployer);
        resp.execute(address(pool), false);
        assertEq(pool.cooldown(), false);

        // update threshold lower to 10% and ensure small sell triggers
        vm.prank(deployer);
        trap.setThreshold(1000); // 10%
        vm.prank(deployer);
        pool.swap(120_000 ether, 0); // 12% sell
        (bool triggered2,,) = trap.shouldRespond();
        assertTrue(triggered2, "should trigger after lowering threshold");
    }
}
