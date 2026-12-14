
 // SPDX-License-Identifier: MIT
 pragma solidity ^0.8.20;

 import {IERC20} from "@openzeppelin/contracts@5.4.0/token/ERC20/IERC20.sol";
 import {SafeERC20} from "@openzeppelin/contracts@5.4.0/token/ERC20/utils/SafeERC20.sol";
 import {Ownable} from "@openzeppelin/contracts@5.4.0/access/Ownable.sol";

 contract TokenAirdrop is Ownable {
     using SafeERC20 for IERC20;

     IERC20 public immutable token;

     constructor(address tokenAddress) Ownable(msg.sender) {
         require(tokenAddress != address(0), "Invalid token");
         token = IERC20(tokenAddress);
     }

     // Custom: Distribute existing tokens
     function airdrop(
         address[] calldata receivers,
         uint256[] calldata amounts
     ) external onlyOwner {
         require(receivers.length == amounts.length, "Length mismatch");
         require(receivers.length > 0, "No receivers");

         for (uint256 i = 0; i < receivers.length; i++) {
             token.safeTransfer(receivers[i], amounts[i]);
         }
     }

     // Custom: Return unused tokens to owner
     function withdrawRemaining(uint256 amount) external onlyOwner {
         token.safeTransfer(owner(), amount);
     }
 }
