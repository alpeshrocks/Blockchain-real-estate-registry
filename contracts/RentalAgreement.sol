// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "./PropertyRegistry.sol";

contract RentalAgreement {
    IERC721 public immutable property;
    struct Lease {
        address landlord;
        address tenant;
        uint256 tokenId;
        uint256 rentPerMonth; // wei
        uint64  startTs;
        uint64  endTs;
        bool    active;
    }
    mapping(bytes32 => Lease) public leases;
    event LeaseCreated(bytes32 id, uint256 tokenId, address landlord, address tenant, uint256 rentPerMonth);
    event RentPaid(bytes32 id, uint256 amount, uint64 ts);
    event LeaseEnded(bytes32 id);

    constructor(address property_){ property = IERC721(property_); }

    function createLease(uint256 tokenId, address tenant, uint256 rentPerMonth, uint64 startTs, uint64 endTs)
        external returns (bytes32) {
        require(property.ownerOf(tokenId) == msg.sender, "Only owner can lease");
        bytes32 id = keccak256(abi.encode(tokenId, msg.sender, tenant, startTs, endTs, block.timestamp));
        leases[id] = Lease({landlord: msg.sender, tenant: tenant, tokenId: tokenId, rentPerMonth: rentPerMonth, startTs: startTs, endTs: endTs, active: true});
        PropertyRegistry(address(property)).setLocked(tokenId, true);
        emit LeaseCreated(id, tokenId, msg.sender, tenant, rentPerMonth);
        return id;
    }

    function payRent(bytes32 id) external payable {
        Lease storage L = leases[id];
        require(L.active, "Inactive");
        require(msg.sender == L.tenant, "Only tenant");
        require(msg.value >= L.rentPerMonth, "Insufficient rent");
        (bool s,) = payable(L.landlord).call{value: msg.value}("");
        require(s, "Payout failed");
        emit RentPaid(id, msg.value, uint64(block.timestamp));
    }

    function endLease(bytes32 id) external {
        Lease storage L = leases[id];
        require(L.active, "Already ended");
        require(msg.sender == L.landlord || msg.sender == L.tenant, "Not allowed");
        L.active = false;
        PropertyRegistry(address(property)).setLocked(L.tokenId, false);
        emit LeaseEnded(id);
    }
}
