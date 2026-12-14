
 // SPDX-License-Identifier: MIT
 pragma solidity ^0.8.20;

 import {ERC20} from "@openzeppelin/contracts@5.4.0/token/ERC20/ERC20.sol";
 import {Ownable} from "@openzeppelin/contracts@5.4.0/access/Ownable.sol";
 import {ERC20Burnable} from "@openzeppelin/contracts@5.4.0/token/ERC20/extensions/ERC20Burnable.sol";
 import {ERC20Pausable} from "@openzeppelin/contracts@5.4.0/token/ERC20/extensions/ERC20Pausable.sol";

 contract KhalidCoin is ERC20, Ownable, ERC20Burnable, ERC20Pausable {

     uint256 public constant INITIAL_SUPPLY = 1_000_000 * 10 ** 18;

     // Store frozen accounts
     mapping(address => bool) public frozenAccounts;

     constructor()
         ERC20("Khalid Coin", "KHC")
         Ownable(msg.sender)
     {
         _mint(msg.sender, INITIAL_SUPPLY);
     }

     // Only owner can mint
     function mint(address to, uint256 amount) public onlyOwner {
         _mint(to, amount);
     }

     // Only owner can pause all token operations
     function pause() public onlyOwner {
         _pause();
     }

     // Only owner can unpause
     function unpause() public onlyOwner {
         _unpause();
     }

     // Only owner can freeze an account
     function freezeAccount(address account) public onlyOwner {
         require(account != address(0), "Invalid address");
         frozenAccounts[account] = true;
     }

     // Only owner can unfreeze an account
     function unfreezeAccount(address account) public onlyOwner {
         frozenAccounts[account] = false;
     }

     // Check account freeze before token balance changes
     function _update(
         address from,
         address to,
         uint256 value
     ) internal override(ERC20, ERC20Pausable) {

         if (from != address(0)) {
             require(!frozenAccounts[from], "Account is frozen");
         }

         super._update(from, to, value);
     }
 }
