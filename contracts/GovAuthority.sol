// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "@openzeppelin/contracts/access/AccessControl.sol";
contract GovAuthority is AccessControl {
    bytes32 public constant GOV_ROLE = keccak256("GOV_ROLE");
    constructor(address admin){ _grantRole(DEFAULT_ADMIN_ROLE, admin); _grantRole(GOV_ROLE, admin); }
    function addGov(address user) external onlyRole(GOV_ROLE){ _grantRole(GOV_ROLE,user); }
    function removeGov(address user) external onlyRole(GOV_ROLE){ _revokeRole(GOV_ROLE,user); }
}
