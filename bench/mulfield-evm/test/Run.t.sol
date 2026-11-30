// SPDX-License-Identifier: MIT
pragma solidity 0.8.31;

import {Bench} from "../src/Bench.sol";

interface Vm {
    function readFile(string calldata path) external view returns (string memory);
    function parseJsonUintArray(string calldata json, string calldata key) external pure returns (uint256[] memory);
    function serializeUint(string calldata obj, string calldata key, uint256[] calldata values)
        external
        returns (string memory);
    function writeJson(string calldata json, string calldata path) external;
}

/// Runs check.py's vectors through the generated Bench and writes each product and its measured gas.
contract Run {
    Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    function testRun() external {
        string memory json = vm.readFile("vectors.json");
        uint256[] memory a = vm.parseJsonUintArray(json, ".a");
        uint256[] memory b = vm.parseJsonUintArray(json, ".b");
        Bench bench = new Bench();
        uint256[] memory c = new uint256[](a.length);
        uint256[] memory g = new uint256[](a.length);
        for (uint256 i; i < a.length; i++) {
            (c[i], g[i]) = bench.mulGas(a[i], b[i]);
        }
        vm.serializeUint("out", "c", c);
        vm.writeJson(vm.serializeUint("out", "gas", g), "outputs.json");
    }
}
