// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/utils/Counters.sol";

contract PropertyRegistry is ERC721URIStorage, AccessControl {
    using Counters for Counters.Counter;
    bytes32 public constant REGISTRAR_ROLE = keccak256("REGISTRAR_ROLE");

    struct PropertyData {
        string docHash;
        string lat;
        string lng;
        address currentOwner;
        bool lockedForEscrow;
    }

    Counters.Counter private _tokenIds;
    mapping(uint256 => PropertyData) public properties;

    event PropertyRegistered(uint256 indexed tokenId, address indexed owner, string lat, string lng, string docHash);
    event PropertyLocked(uint256 indexed tokenId, bool locked);

    constructor(address admin) ERC721("RealEstateProperty", "RPROP") {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(REGISTRAR_ROLE, admin);
    }

    function registerProperty(
        address owner_,
        string memory tokenURI_,
        string memory lat_,
        string memory lng_,
        string memory docHash_
    ) external onlyRole(REGISTRAR_ROLE) returns (uint256) {
        _tokenIds.increment();
        uint256 newId = _tokenIds.current();
        _safeMint(owner_, newId);
        _setTokenURI(newId, tokenURI_);
        properties[newId] = PropertyData({ docHash: docHash_, lat: lat_, lng: lng_, currentOwner: owner_, lockedForEscrow: false });
        emit PropertyRegistered(newId, owner_, lat_, lng_, docHash_);
        return newId;
    }

    function setLocked(uint256 tokenId, bool locked) external onlyRole(REGISTRAR_ROLE) {
        require(_exists(tokenId), "No token");
        properties[tokenId].lockedForEscrow = locked;
        emit PropertyLocked(tokenId, locked);
    }

    function _update(address to, uint256 tokenId, address auth) internal override returns (address) {
        require(!properties[tokenId].lockedForEscrow, "Locked in escrow");
        properties[tokenId].currentOwner = to;
        return super._update(to, tokenId, auth);
    }
}
