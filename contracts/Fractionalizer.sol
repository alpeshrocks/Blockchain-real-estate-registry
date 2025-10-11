// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";

contract FractionToken is ERC20, AccessControl {
    bytes32 public constant ISSUER_ROLE = keccak256("ISSUER_ROLE");
    uint256 public immutable propertyId;

    constructor(string memory name_, string memory symbol_, uint256 propertyId_, address admin, uint256 initialSupply)
        ERC20(name_, symbol_) {
        propertyId = propertyId_;
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(ISSUER_ROLE, admin);
        _mint(admin, initialSupply);
    }

    function mint(address to, uint256 amount) external onlyRole(ISSUER_ROLE) { _mint(to, amount); }
}

contract Fractionalizer is AccessControl {
    bytes32 public constant ISSUER_ROLE = keccak256("ISSUER_ROLE");
    struct ShareInfo { address token; uint256 supply; }
    mapping(uint256 => ShareInfo) public fractions;
    event FractionCreated(uint256 indexed propertyId, address token, uint256 supply);

    constructor(address admin) { _grantRole(DEFAULT_ADMIN_ROLE, admin); _grantRole(ISSUER_ROLE, admin); }

    function createFractions(uint256 propertyId, string memory name_, string memory symbol_, uint256 supply_)
        external onlyRole(ISSUER_ROLE) returns (address) {
        require(fractions[propertyId].token == address(0), "Already fractionalized");
        FractionToken tok = new FractionToken(name_, symbol_, propertyId, msg.sender, supply_);
        fractions[propertyId] = ShareInfo({token: address(tok), supply: supply_});
        emit FractionCreated(propertyId, address(tok), supply_);
        return address(tok);
    }
}
