// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "@openzeppelin/contracts/access/AccessControl.sol";
contract DIDRegistry is AccessControl {
    bytes32 public constant VERIFIER_ROLE = keccak256("VERIFIER_ROLE");
    mapping(address => bool) public isVerified;
    event Verified(address indexed user, bool status);
    constructor(address admin){ _grantRole(DEFAULT_ADMIN_ROLE, admin); _grantRole(VERIFIER_ROLE, admin); }
    function setVerified(address user, bool status) external onlyRole(VERIFIER_ROLE){ isVerified[user]=status; emit Verified(user,status); }
}
