// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import "./Approvals.sol";
import "./TaxModule.sol";
import "./DIDRegistry.sol";
import "./PropertyRegistry.sol";

contract Escrow is Ownable {
    IERC721 public immutable property;
    Approvals public approvals;
    TaxModule public taxModule;
    DIDRegistry public did;

    struct Deal {
        address buyer;
        address seller;
        address region;
        uint256 price;
        bool funded;
        bool settled;
        uint256 tokenId;
        bytes32 approvalKey;
    }
    mapping(bytes32 => Deal) public deals;
    event DealCreated(bytes32 indexed id, uint256 tokenId, address buyer, address seller, uint256 price);
    event Funded(bytes32 indexed id, uint256 amount);
    event Settled(bytes32 indexed id, uint256 paidToSeller, uint256 taxAmount);

    constructor(address property_, address approvals_, address taxModule_, address did_) {
        property = IERC721(property_);
        approvals = Approvals(approvals_);
        taxModule = TaxModule(taxModule_);
        did = DIDRegistry(did_);
    }

    function createDeal(uint256 tokenId, address buyer, address seller, address region, uint256 price)
        external returns (bytes32) {
        require(property.ownerOf(tokenId) == seller, "Seller not owner");
        require(did.isVerified(buyer) && did.isVerified(seller), "KYC required");
        PropertyRegistry(address(property)).setLocked(tokenId, true);
        bytes32 id = keccak256(abi.encode(tokenId, buyer, seller, block.timestamp));
        deals[id] = Deal({ buyer: buyer, seller: seller, region: region, price: price, funded: false, settled: false, tokenId: tokenId, approvalKey: id });
        emit DealCreated(id, tokenId, buyer, seller, price);
        return id;
    }

    function fund(bytes32 id) external payable {
        Deal storage d = deals[id];
        require(!d.funded && !d.settled, "Bad state");
        require(msg.sender == d.buyer, "Only buyer funds");
        require(msg.value == d.price, "Incorrect amount");
        d.funded = true;
        emit Funded(id, msg.value);
    }

    function settle(bytes32 id) external {
        Deal storage d = deals[id];
        require(d.funded && !d.settled, "Bad state");
        require(approvals.isAllApproved(d.approvalKey), "Approvals pending");
        uint256 taxAmount = taxModule.computeTax(d.region, d.price);
        uint256 sellerAmount = d.price - taxAmount;
        d.settled = true;
        property.safeTransferFrom(d.seller, d.buyer, d.tokenId);
        PropertyRegistry(address(property)).setLocked(d.tokenId, false);
        (bool s1,) = payable(d.seller).call{value: sellerAmount}("");
        require(s1, "Seller payout failed");
        (bool s2,) = payable(owner()).call{value: taxAmount}("");
        require(s2, "Tax payout failed");
        emit Settled(id, sellerAmount, taxAmount);
    }
}
