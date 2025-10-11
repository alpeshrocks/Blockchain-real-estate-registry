// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "@openzeppelin/contracts/access/AccessControl.sol";
interface ITaxOracle { function getDynamicRate(address region) external view returns (uint256); }
contract TaxModule is AccessControl {
    bytes32 public constant GOV_ROLE = keccak256("GOV_ROLE");
    mapping(address => uint256) public baseRates; // bps
    ITaxOracle public oracle;
    event BaseRateUpdated(address indexed region, uint256 bps);
    event OracleUpdated(address oracle);
    constructor(address admin) { _grantRole(DEFAULT_ADMIN_ROLE, admin); _grantRole(GOV_ROLE, admin); }
    function setBaseRate(address region, uint256 bps) external onlyRole(GOV_ROLE) { require(bps <= 10000); baseRates[region]=bps; emit BaseRateUpdated(region,bps); }
    function setOracle(address oracle_) external onlyRole(GOV_ROLE) { oracle = ITaxOracle(oracle_); emit OracleUpdated(oracle_); }
    function computeTax(address region, uint256 amount) external view returns (uint256) {
        uint256 bps = baseRates[region];
        if (address(oracle) != address(0)) { uint256 dyn = oracle.getDynamicRate(region); bps += dyn; }
        if (bps > 10000) bps = 10000;
        return amount * bps / 10000;
    }
}
