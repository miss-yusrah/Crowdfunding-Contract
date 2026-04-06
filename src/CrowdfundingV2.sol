// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {CrowdfundingV1} from "./CrowdfundingV1.sol";

/// @custom:oz-upgrades-from CrowdfundingV1
contract CrowdfundingV2 is CrowdfundingV1 {
    mapping(address => uint256) public claimedRefunds;

    event DeadlineExtended(uint256 newDeadline);
    event RefundClaimed(address indexed contributor, uint256 amount);

    function version() external pure returns (uint256) {
        return 2;
    }

    function extendDeadline(uint256 newDeadline) external onlyOwner {
        require(newDeadline > deadline, "New deadline must be later");
        require(block.timestamp < deadline, "Cannot extend after deadline passed");
        deadline = newDeadline;
        emit DeadlineExtended(newDeadline);
    }

    function claimRefund() external nonReentrant {
        require(block.timestamp >= deadline, "Crowdfunding not ended");
        require(totalRaised < goal, "Goal reached, no refunds");

        uint256 amount = contributions[msg.sender];
        require(amount > 0, "No contribution to claim");

        contributions[msg.sender] = 0;
        claimedRefunds[msg.sender] = amount;

        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "Transfer failed");
        emit RefundClaimed(msg.sender, amount);
    }

    function getClaimedRefund(address account) external view returns (uint256) {
        return claimedRefunds[account];
    }
}