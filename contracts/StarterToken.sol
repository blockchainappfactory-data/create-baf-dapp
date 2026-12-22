// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Capped} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Capped.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title StarterToken (pilot)
/// @notice A minimal capped ERC-20: fixed max supply, owner-only minting.
/// @dev Pilot scope only. Production features such as pause, permits,
///      role separation, vesting, signed mints and audits are not included.
contract StarterToken is ERC20, ERC20Capped, Ownable {
    constructor(string memory name_, string memory symbol_, uint256 cap_, uint256 initialSupply_, address owner_)
        ERC20(name_, symbol_)
        ERC20Capped(cap_)
        Ownable(owner_)
    {
        if (initialSupply_ > 0) _mint(owner_, initialSupply_);
    }

    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount);
    }

    function _update(address from, address to, uint256 value) internal override(ERC20, ERC20Capped) {
        super._update(from, to, value);
    }
}
