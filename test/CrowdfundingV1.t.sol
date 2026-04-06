// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {Upgrades} from "openzeppelin-foundry-upgrades/Upgrades.sol";
import {CrowdfundingV1} from "../src/CrowdfundingV1.sol";

contract CrowdfundingV1Test is Test {
    CrowdfundingV1 public crowdfunding;
    address internal owner;
    address internal contributor1;
    address internal contributor2;

    uint256 public goal = 10 ether;
    uint256 public deadline;

    receive() external payable {}

    function setUp() public {
        owner = makeAddr("owner");
        contributor1 = makeAddr("contributor1");
        contributor2 = makeAddr("contributor2");
        deadline = block.timestamp + 1 days;

        vm.deal(contributor1, 10 ether);
        vm.deal(contributor2, 10 ether);

        address proxy = Upgrades.deployUUPSProxy(
            "CrowdfundingV1.sol:CrowdfundingV1",
            abi.encodeCall(CrowdfundingV1.initialize, (owner, goal, deadline))
        );
        crowdfunding = CrowdfundingV1(payable(proxy));
    }

    function test_Contribute() public {
        vm.prank(contributor1);
        crowdfunding.contribute{value: 1 ether}();
        assertEq(crowdfunding.contributions(contributor1), 1 ether);
        assertEq(crowdfunding.totalRaised(), 1 ether);
    }

    function test_Withdraw_Success() public {
        vm.prank(contributor1);
        crowdfunding.contribute{value: 5 ether}();
        vm.prank(contributor2);
        crowdfunding.contribute{value: 5 ether}();

        vm.warp(deadline + 1);

        uint256 ownerBalanceBefore = owner.balance;
        vm.prank(owner);
        crowdfunding.withdraw();
        assertEq(address(crowdfunding).balance, 0);
        assertEq(owner.balance, ownerBalanceBefore + 10 ether);
        assertTrue(crowdfunding.goalReached());
    }

    function test_Withdraw_Fail_BeforeDeadline() public {
        vm.prank(contributor1);
        crowdfunding.contribute{value: 10 ether}();

        vm.prank(owner);
        vm.expectRevert("Crowdfunding not ended");
        crowdfunding.withdraw();
    }

    function test_Withdraw_Fail_GoalNotReached() public {
        vm.prank(contributor1);
        crowdfunding.contribute{value: 5 ether}();

        vm.warp(deadline + 1);

        vm.prank(owner);
        vm.expectRevert("Goal not reached");
        crowdfunding.withdraw();
    }

    function test_Refund_Success() public {
        vm.prank(contributor1);
        crowdfunding.contribute{value: 5 ether}();

        vm.warp(deadline + 1);

        vm.prank(contributor1);
        crowdfunding.refund();
        assertEq(crowdfunding.contributions(contributor1), 0);
    }

    function test_Refund_Fail_GoalReached() public {
        vm.prank(contributor1);
        crowdfunding.contribute{value: 10 ether}();

        vm.warp(deadline + 1);

        vm.prank(contributor1);
        vm.expectRevert("Goal reached, cannot refund");
        crowdfunding.refund();
    }
}