// SPDX-License-Identifier: MIT
pragma solidity 0.8.20; //Do not change the solidity version as it negatively impacts submission grading

import "hardhat/console.sol";
import "./ExampleExternalContract.sol";

contract Staker {
    ExampleExternalContract public exampleExternalContract;
    mapping ( address => uint256 ) public balances;
    uint256 public constant threshold = 1 ether;
    uint256 public deadline;
    bool public openForWithdraw;

    modifier notCompleted() {
        require(!exampleExternalContract.completed(), "External contract already completed");
        _;
}

    constructor(address exampleExternalContractAddress) {
        exampleExternalContract = ExampleExternalContract(exampleExternalContractAddress);
         deadline = block.timestamp + 72 hours;
    }

    // Event to emit when a user stakes funds
    event Stake(address indexed user, uint256 amount);

    // Collect funds in a payable `stake()` function and track individual `balances` with a mapping:
    // (Make sure to add a `Stake(address,uint256)` event and emit it for the frontend `All Stakings` tab to display)

    // Payable stake function
    function stake() external payable {
        require(block.timestamp < deadline, "Staking period is over");
        require(msg.value > 0, "Must stake more than 0");

        // Update user balance
        balances[msg.sender] += msg.value;

        // Emit the Stake event for frontend display
        emit Stake(msg.sender, msg.value);
    }

    // After some `deadline` allow anyone to call an `execute()` function
    // If the deadline has passed and the threshold is met, it should call `exampleExternalContract.complete{value: address(this).balance}()`
    function execute() public notCompleted {
        require(block.timestamp >= deadline, "Deadline not reached");

        if (address(this).balance >= threshold) {
            // Success path
            exampleExternalContract.complete{value: address(this).balance}();
        } else {
            // Allow users to withdraw
            openForWithdraw = true;
        }
    }

    // If the `threshold` was not met, allow everyone to call a `withdraw()` function to withdraw their balance
        // Allow users to withdraw if openForWithdraw is set
    function withdraw() public notCompleted {
        require(openForWithdraw, "Withdrawals not allowed");
        uint256 balance = balances[msg.sender];
        require(balance > 0, "No balance to withdraw");

        balances[msg.sender] = 0;
        payable(msg.sender).transfer(balance);
    }

    // Add a `timeLeft()` view function that returns the time left before the deadline for the frontend
        // Returns time left before deadline
    function timeLeft() public view returns (uint256) {
        if (block.timestamp >= deadline) {
            return 0;
        } else {
            return deadline - block.timestamp;
        }
    }

    // Add the `receive()` special function that receives eth and calls stake()
    receive() external payable {
        this.stake();
    }
}
