// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
contract Approvals {
    struct Approval { bool buyer; bool seller; bool lender; bool government; }
    mapping(bytes32 => Approval) public approvals;
    event Approved(bytes32 indexed escrowId, string role);
    function approve(bytes32 escrowId, string memory role) external {
        bytes32 r = keccak256(bytes(role));
        if (r == keccak256("buyer")) approvals[escrowId].buyer = true;
        else if (r == keccak256("seller")) approvals[escrowId].seller = true;
        else if (r == keccak256("lender")) approvals[escrowId].lender = true;
        else if (r == keccak256("government")) approvals[escrowId].government = true;
        else revert("Unknown role");
        emit Approved(escrowId, role);
    }
    function isAllApproved(bytes32 escrowId) external view returns (bool) {
        Approval memory a = approvals[escrowId];
        return a.buyer && a.seller && a.lender && a.government;
    }
}
