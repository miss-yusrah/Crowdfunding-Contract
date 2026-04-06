// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {Upgrades} from "openzeppelin-foundry-upgrades/Upgrades.sol";
import {CrowdfundingV1} from "../src/CrowdfundingV1.sol";
import {CrowdfundingV2} from "../src/CrowdfundingV2.sol";

contract CrowdfundingV2Test is Test {
    CrowdfundingV1 public crowdfunding;
    CrowdfundingV2 public crowdfundingV2;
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
        vm.deal(owner, 10 ether);

        address proxy = Upgrades.deployUUPSProxy(
            "CrowdfundingV1.sol:CrowdfundingV1",
            abi.encodeCall(CrowdfundingV1.initialize, (owner, goal, deadline))
        );
        crowdfunding = CrowdfundingV1(payable(proxy));
    }

    function test_UpgradeToV2() public {
        vm.startPrank(owner);
        Upgrades.upgradeProxy(
            address(crowdfunding),
            "CrowdfundingV2.sol:CrowdfundingV2",
            ""
        );
        vm.stopPrank();
        
        crowdfundingV2 = CrowdfundingV2(payable(address(crowdfunding)));
        
        assertEq(crowdfundingV2.version(), 2);
        assertEq(crowdfundingV2.owner(), owner);
    }

    function test_ExtendDeadline() public {
        vm.startPrank(owner);
        Upgrades.upgradeProxy(
            address(crowdfunding),
            "CrowdfundingV2.sol:CrowdfundingV2",
            ""
        );
        crowdfundingV2 = CrowdfundingV2(payable(address(crowdfunding)));

        uint256 newDeadline = deadline + 7 days;
        crowdfundingV2.extendDeadline(newDeadline);
        
        assertEq(crowdfundingV2.deadline(), newDeadline);
        vm.stopPrank();
    }

    function test_ExtendDeadlineReverts() public {
        vm.startPrank(owner);
        Upgrades.upgradeProxy(
            address(crowdfunding),
            "CrowdfundingV2.sol:CrowdfundingV2",
            ""
        );
        crowdfundingV2 = CrowdfundingV2(payable(address(crowdfunding)));

        vm.expectRevert("New deadline must be later");
        crowdfundingV2.extendDeadline(deadline - 1);
        vm.stopPrank();
    }

    function test_ClaimRefund() public {        
        vm.prank(contributor1);
        crowdfunding.contribute{value: 5 ether}();

        vm.warp(deadline + 1);

        vm.startPrank(owner);
        Upgrades.upgradeProxy(
            address(crowdfunding),
            "CrowdfundingV2.sol:CrowdfundingV2",
            ""
        );
        vm.stopPrank();
        
        crowdfundingV2 = CrowdfundingV2(payable(address(crowdfunding)));

        uint256 balanceBefore = contributor1.balance;
        
        vm.prank(contributor1);
        crowdfundingV2.claimRefund();
        
        assertEq(crowdfundingV2.claimedRefunds(contributor1), 5 ether);
        assertEq(contributor1.balance, balanceBefore + 5 ether);
    }

    function test_ClaimRefundRevertsWhenGoalReached() public {        
        vm.prank(contributor1);
        crowdfunding.contribute{value: 10 ether}();

        vm.warp(deadline + 1);

        vm.startPrank(owner);
        Upgrades.upgradeProxy(
            address(crowdfunding),
            "CrowdfundingV2.sol:CrowdfundingV2",
            ""
        );
        vm.stopPrank();
        
        crowdfundingV2 = CrowdfundingV2(payable(address(crowdfunding)));

        vm.prank(contributor1);
        vm.expectRevert("Goal reached, no refunds");
        crowdfundingV2.claimRefund();
    }
}