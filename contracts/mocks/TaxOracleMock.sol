// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
contract TaxOracleMock {
    mapping(address => uint256) public rate; // bps
    function set(address region, uint256 bps) external { rate[region]=bps; }
    function getDynamicRate(address region) external view returns (uint256){ return rate[region]; }
}
